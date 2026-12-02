#!/usr/bin/env python3
"""إرسال إشعار FCM (HTTP v1) يدوياً أو تلقائياً للخبر العاجل.

المبادئ:
- لا يعمل إلا عند توفر بيانات حساب خدمة FCM صراحةً.
- الوضع الافتراضي معاينة (dry-run) يطبع الرسالة دون إرسال.
- لا يطبع أي سر أو رمز وصول في السجلات.
- لا يخزّن رموز أجهزة؛ الإرسال عبر موضوع (topic) وليس عبر سجل رموز.
- الأخبار العاجلة تُرسل مرة واحدة لكل معرف، عبر ملف حالة يمرَّر صراحةً.

الاستخدام:
  # معاينة إشعار يدوي
  python backend/tools/send_notification.py --title "عنوان" --body "نص" --dry-run

  # إرسال فعلي (يتطلب FCM_SERVICE_ACCOUNT_JSON أو FCM_SERVICE_ACCOUNT_FILE)
  python backend/tools/send_notification.py --title "عنوان" --body "نص"

  # فحص أعلى خبر عاجل في latest.json (معاينة افتراضية)
  python backend/tools/send_notification.py --from-latest public_data/latest.json --threshold 9 --dry-run

متغيرات البيئة:
  FCM_SERVICE_ACCOUNT_JSON   محتوى JSON لحساب الخدمة (سرّي)
  FCM_SERVICE_ACCOUNT_FILE   مسار ملف حساب الخدمة (سرّي، غير مرفوع للمستودع)
  FCM_PROJECT_ID             اختياري؛ يُقرأ من حساب الخدمة إن غاب
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "backend") not in sys.path:
    sys.path.insert(0, str(ROOT / "backend"))

from common import redact_url, safe_error, write_json_atomic  # noqa: E402

FCM_SCOPE = "https://www.googleapis.com/auth/firebase.messaging"
FCM_ENDPOINT = "https://fcm.googleapis.com/v1/projects/{project}/messages:send"
TOPIC_RE = re.compile(r"^[A-Za-z0-9._~%-]+$")


class NotificationError(Exception):
    """خطأ إعداد/إرسال واضح للمشغّل."""


def _now_iso() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _force_utf8_stdio() -> None:
    """يضمن طباعة العربية على وحدات التحكم التي تستخدم ترميزاً قديماً."""
    for stream in (sys.stdout, sys.stderr):
        reconfigure = getattr(stream, "reconfigure", None)
        if callable(reconfigure):
            try:
                reconfigure(encoding="utf-8", errors="replace")
            except (ValueError, OSError):
                pass


def normalize_topic(value: str) -> str:
    topic = (value or "").strip()
    if not topic:
        return "news_all"
    if not TOPIC_RE.match(topic):
        raise NotificationError(
            "topic must match [A-Za-z0-9._~%-]+ (FCM topic rules)"
        )
    return topic


def load_service_account() -> dict[str, Any] | None:
    raw = (os.environ.get("FCM_SERVICE_ACCOUNT_JSON") or "").strip()
    if raw:
        try:
            data = json.loads(raw)
        except json.JSONDecodeError as exc:
            raise NotificationError(
                f"FCM_SERVICE_ACCOUNT_JSON is not valid JSON: {safe_error(exc)}"
            ) from exc
        if not isinstance(data, dict):
            raise NotificationError("FCM_SERVICE_ACCOUNT_JSON must be an object")
        return data
    path = (os.environ.get("FCM_SERVICE_ACCOUNT_FILE") or "").strip()
    if path:
        file_path = Path(path)
        if not file_path.is_file():
            raise NotificationError("FCM_SERVICE_ACCOUNT_FILE does not exist")
        try:
            data = json.loads(file_path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            raise NotificationError(
                f"FCM_SERVICE_ACCOUNT_FILE is unreadable: {safe_error(exc)}"
            ) from exc
        if not isinstance(data, dict):
            raise NotificationError("service account file must be a JSON object")
        return data
    return None


def build_message(
    *,
    title: str,
    body: str,
    topic: str,
    category: str | None = None,
    link: str | None = None,
    article_id: str | None = None,
    kind: str = "manual",
    notification_id: str | None = None,
) -> dict[str, Any]:
    clean_title = (title or "").strip()
    if not clean_title:
        raise NotificationError("title is required")
    nid = notification_id or f"{kind}-{int(datetime.now(timezone.utc).timestamp())}"
    data = {
        "kind": kind,
        "notification_id": nid,
        "created_at": _now_iso(),
    }
    if category:
        data["category"] = category
    if link:
        data["link"] = redact_url(link)
    if article_id:
        data["article_id"] = article_id
    android_channel = "news_breaking" if kind == "breaking" else "news_default"
    return {
        "message": {
            "topic": normalize_topic(topic),
            "notification": {
                "title": clean_title[:160],
                "body": (body or "").strip()[:500],
            },
            "data": data,
            "android": {
                "priority": "high" if kind == "breaking" else "normal",
                "notification": {
                    "channel_id": android_channel,
                    "sound": "default",
                },
            },
            "webpush": {
                "headers": {"Urgency": "high" if kind == "breaking" else "normal"},
                "notification": {"icon": "/icons/Icon-192.png"},
            },
        }
    }


def get_access_token(service_account: dict[str, Any]) -> tuple[str, str]:
    try:
        from google.auth.transport.requests import Request  # type: ignore
        from google.oauth2 import service_account  # type: ignore
    except ImportError as exc:  # pragma: no cover - depends on environment
        raise NotificationError(
            "google-auth is required for real FCM sending; install backend/requirements.txt"
        ) from exc

    project_id = (
        os.environ.get("FCM_PROJECT_ID")
        or str(service_account.get("project_id") or "")
    ).strip()
    if not project_id:
        raise NotificationError("FCM project id is missing")

    try:
        credentials = service_account.Credentials.from_service_account_info(
            service_account, scopes=[FCM_SCOPE]
        )
        credentials.refresh(Request())
    except Exception as exc:  # noqa: BLE001 - نُحوّل الخطأ لرسالة آمنة
        raise NotificationError(
            f"failed to obtain FCM access token: {safe_error(exc)}"
        ) from exc
    token = str(getattr(credentials, "token", "") or "")
    if not token:
        raise NotificationError("FCM access token is empty")
    return project_id, token


def send_message(message: dict[str, Any], service_account: dict[str, Any]) -> str:
    import requests

    project_id, token = get_access_token(service_account)
    url = FCM_ENDPOINT.format(project=project_id)
    try:
        response = requests.post(
            url,
            json=message,
            headers={
                "Authorization": f"Bearer {token}",
                "Content-Type": "application/json; charset=utf-8",
            },
            timeout=20,
        )
    except requests.RequestException as exc:
        raise NotificationError(f"FCM request failed: {safe_error(exc)}") from exc
    if response.status_code >= 400:
        # لا نطبع الرمز ولا الرؤوس؛ فقط رمز الحالة ومقتطف آمن.
        detail = response.text[:300].replace("\n", " ") if response.text else ""
        raise NotificationError(
            f"FCM rejected the message: HTTP {response.status_code} {detail}"
        )
    try:
        document = response.json()
    except ValueError:
        document = {}
    return str(document.get("name") or "ok")


def find_breaking(
    latest_path: Path,
    threshold: int,
    state_path: Path,
    *,
    force: bool = False,
) -> dict[str, Any] | None:
    if not latest_path.is_file():
        raise NotificationError(f"latest file not found: {latest_path}")
    try:
        document = json.loads(latest_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise NotificationError(f"latest file is invalid: {safe_error(exc)}") from exc
    articles = document.get("articles") if isinstance(document, dict) else None
    if not isinstance(articles, list):
        raise NotificationError("latest file has no articles list")

    candidates = []
    for article in articles:
        if not isinstance(article, dict):
            continue
        try:
            score = int(article.get("importance_score") or 0)
        except (TypeError, ValueError):
            continue
        if score < threshold:
            continue
        article_id = str(article.get("id") or "")
        title = str(article.get("editorial_title") or article.get("title") or "").strip()
        if article_id and title:
            candidates.append((score, article_id, title, article))
    if not candidates:
        return None
    candidates.sort(key=lambda item: item[0], reverse=True)

    already: set[str] = set()
    if state_path.is_file():
        try:
            state = json.loads(state_path.read_text(encoding="utf-8"))
            ids = state.get("notified_ids") if isinstance(state, dict) else None
            if isinstance(ids, list):
                already = {str(value) for value in ids}
        except (OSError, json.JSONDecodeError):
            already = set()

    for score, article_id, title, article in candidates:
        if not force and article_id in already:
            continue
        return {
            "score": score,
            "article_id": article_id,
            "title": title,
            "summary": str(
                article.get("editorial_summary") or article.get("summary_ar") or ""
            ).strip(),
            "category": str(article.get("category") or ""),
            "link": str(article.get("url") or ""),
        }
    return None


def remember_breaking(state_path: Path, article_id: str) -> None:
    state: dict[str, Any] = {"notified_ids": []}
    if state_path.is_file():
        try:
            loaded = json.loads(state_path.read_text(encoding="utf-8"))
            if isinstance(loaded, dict) and isinstance(
                loaded.get("notified_ids"), list
            ):
                state = loaded
        except (OSError, json.JSONDecodeError):
            pass
    ids = [str(value) for value in state.get("notified_ids", [])]
    if article_id not in ids:
        ids.append(article_id)
    state["notified_ids"] = ids[-200:]
    state["updated_at"] = _now_iso()
    state_path.parent.mkdir(parents=True, exist_ok=True)
    write_json_atomic(state_path, state)


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="FCM notification sender")
    parser.add_argument("--title", default="")
    parser.add_argument("--body", default="")
    parser.add_argument("--topic", default="news_all")
    parser.add_argument("--category", default="")
    parser.add_argument("--link", default="")
    parser.add_argument("--article-id", default="")
    parser.add_argument("--kind", choices=("manual", "breaking", "system"), default="manual")
    parser.add_argument("--notification-id", default="")
    parser.add_argument("--from-latest", default="")
    parser.add_argument("--threshold", type=int, default=9)
    parser.add_argument("--state", default=".work/notification_state.json")
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    _force_utf8_stdio()
    args = parse_args(argv)
    try:
        topic = normalize_topic(args.topic)
        if args.from_latest:
            latest = Path(args.from_latest)
            state = Path(args.state)
            breaking = find_breaking(
                latest, args.threshold, state, force=args.force
            )
            if breaking is None:
                print(json.dumps({"status": "no_breaking_news"}, ensure_ascii=False))
                return 0
            message = build_message(
                title=breaking["title"],
                body=breaking["summary"],
                topic=topic,
                category=breaking["category"],
                link=breaking["link"],
                article_id=breaking["article_id"],
                kind="breaking",
                notification_id=f"breaking-{breaking['article_id']}",
            )
        else:
            message = build_message(
                title=args.title,
                body=args.body,
                topic=topic,
                category=args.category or None,
                link=args.link or None,
                article_id=args.article_id or None,
                kind=args.kind,
                notification_id=args.notification_id or None,
            )

        if args.dry_run:
            print(json.dumps({"dry_run": True, "message": message}, ensure_ascii=False, indent=2))
            return 0

        service_account = load_service_account()
        if service_account is None:
            raise NotificationError(
                "FCM credentials are not configured (FCM_SERVICE_ACCOUNT_JSON or "
                "FCM_SERVICE_ACCOUNT_FILE). Refusing to pretend a notification was sent."
            )

        name = send_message(message, service_account)
        if args.from_latest:
            remember_breaking(Path(args.state), str(message["message"]["data"]["article_id"]))
        print(json.dumps({"status": "sent", "name": name}, ensure_ascii=False))
        return 0
    except NotificationError as exc:
        print(f"[error] {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
