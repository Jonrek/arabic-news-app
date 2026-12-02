#!/usr/bin/env python3
"""إعادة تحرير محدودة وآمنة لأرشيف الأخبار (بدفعات صغيرة).

المبدأ:
- لا يعيد تصنيف كل الأخبار في كل تشغيل.
- يستهدف فقط الأخبار التي تحتاج تحريراً (fallback أو أسلوب "source_arabic").
- يحفظ النص الأصلي دائماً في title_original / summary_original.
- يسجّل حالة كل خبر في ledger لمنع التكرار وحساب المحاولات.
- يأخذ نسخة احتياطية قبل الكتابة، ويدعم --rollback.

الاستخدام:
  # عرض الخطة فقط (آمن، افتراضي)
  python backend/tools/reedit_archive.py --limit 5

  # تنفيذ فعلي
  python backend/tools/reedit_archive.py --limit 5 --apply

  # تراجع عن نسخة احتياطية
  python backend/tools/reedit_archive.py --rollback .work/reedit_backup_2026....json

يتطلب مفتاح مزوّد AI واحداً على الأقل (GEMINI/GROQ/OPENROUTER) للتنفيذ الفعلي؛
بدون مفاتيح يعمل في وضع المعاينة فقط.
"""
from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Callable

ROOT = Path(__file__).resolve().parents[2]
BACKEND = ROOT / "backend"
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

from classifier import ClassifierConfig, classify_articles  # noqa: E402
from common import load_dotenv, utcnow_iso, write_json_atomic  # noqa: E402

AI_PROVIDERS = {"gemini", "groq", "openrouter"}


def _now_stamp() -> str:
    return datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")


def load_latest(path: Path) -> dict[str, Any]:
    with open(path, "r", encoding="utf-8") as handle:
        document = json.load(handle)
    if not isinstance(document, dict) or not isinstance(document.get("articles"), list):
        raise ValueError("latest.json has an unexpected structure")
    return document


def needs_reedit(article: dict[str, Any]) -> bool:
    provider = str(article.get("classification_provider") or "")
    style = str(article.get("editorial_style") or "")
    status = str(article.get("editorial_status") or "")
    if provider == "local_fallback":
        return True
    if style in {"source_arabic", "translated_arabic"}:
        return True
    if status in {"", "pending", "failed"}:
        return True
    if not article.get("editorial_title") or not article.get("editorial_summary"):
        return True
    return False


def select_candidates(
    articles: list[dict[str, Any]],
    ledger: dict[str, Any],
    limit: int,
    max_attempts: int,
    force: bool = False,
) -> list[dict[str, Any]]:
    selected: list[dict[str, Any]] = []
    for article in articles:
        if len(selected) >= limit:
            break
        item_id = str(article.get("id") or "")
        if not item_id or not needs_reedit(article):
            continue
        record = ledger.get(item_id) or {}
        if not force and record.get("status") == "done":
            continue
        if not force and int(record.get("attempts") or 0) >= max_attempts:
            continue
        selected.append(article)
    return selected


def build_reedit_input(article: dict[str, Any]) -> dict[str, Any]:
    """يبني نسخة عمل تعتمد النص الأصلي لا المحرر."""
    work = dict(article)
    work["title"] = article.get("title_original") or article.get("title") or ""
    work["summary_ar"] = (
        article.get("summary_original")
        or article.get("summary_ar")
        or article.get("content")
        or ""
    )
    return work


def merge_reedit(
    original: dict[str, Any], edited: dict[str, Any], now: str
) -> dict[str, Any]:
    merged = dict(original)
    merged["title_original"] = (
        original.get("title_original") or original.get("title") or ""
    )
    merged["summary_original"] = (
        original.get("summary_original")
        or original.get("summary_ar")
        or original.get("content")
        or ""
    )
    merged["editorial_title"] = edited.get("editorial_title") or merged["title_original"]
    merged["editorial_summary"] = (
        edited.get("editorial_summary") or edited.get("summary_ar") or ""
    )
    merged["editorial_style"] = edited.get("editorial_style") or "professional_arabic"
    merged["title"] = merged["editorial_title"]
    merged["summary_ar"] = merged["editorial_summary"]
    merged["category"] = edited.get("category") or original.get("category")
    merged["importance_score"] = edited.get(
        "importance_score", original.get("importance_score")
    )
    merged["classification_provider"] = edited.get("classification_provider")
    merged["classification_status"] = edited.get("classification_status")
    merged["editorial_status"] = "done"
    merged["editorial_updated_at"] = now
    return merged


def run(
    latest_path: Path,
    ledger_path: Path,
    backup_dir: Path,
    limit: int,
    max_attempts: int,
    dry_run: bool,
    force: bool,
    classify_fn: Callable[..., tuple[list[dict[str, Any]], dict[str, Any]]] | None = None,
    config: ClassifierConfig | None = None,
) -> dict[str, Any]:
    document = load_latest(latest_path)
    articles: list[dict[str, Any]] = list(document["articles"])
    ledger: dict[str, Any] = {}
    if ledger_path.is_file():
        try:
            loaded = json.loads(ledger_path.read_text(encoding="utf-8"))
            if isinstance(loaded, dict):
                ledger = loaded
        except (OSError, json.JSONDecodeError):
            ledger = {}

    candidates = select_candidates(articles, ledger, limit, max_attempts, force)
    plan = {
        "input": str(latest_path),
        "total_articles": len(articles),
        "candidates": len(candidates),
        "limit": limit,
        "dry_run": dry_run,
        "ids": [str(a.get("id")) for a in candidates],
    }
    if dry_run or not candidates:
        return {"plan": plan, "updated": 0, "failed": 0}

    classify_fn = classify_fn or classify_articles
    config = config or ClassifierConfig.from_env()
    available = [
        name
        for name, key in (
            ("gemini", config.gemini_key),
            ("groq", config.groq_key),
            ("openrouter", config.openrouter_key),
        )
        if key
    ]
    if not available:
        raise RuntimeError(
            "لا يوجد مفتاح مزوّد AI. أضف GEMINI_API_KEY أو GROQ_API_KEY أو "
            "OPENROUTER_API_KEY في .env قبل التنفيذ الفعلي، أو استخدم --dry-run."
        )

    working = [build_reedit_input(article) for article in candidates]
    edited_list, _stats = classify_fn(working, config, force=True)
    edited_by_id = {str(item.get("id")): item for item in edited_list}

    now = utcnow_iso()
    updated = 0
    failed = 0
    by_id = {str(article.get("id")): article for article in articles}
    for original in candidates:
        item_id = str(original.get("id"))
        edited = edited_by_id.get(item_id)
        record = dict(ledger.get(item_id) or {})
        record["attempts"] = int(record.get("attempts") or 0) + 1
        record["last_attempt_at"] = now
        if not edited or str(edited.get("classification_provider")) not in AI_PROVIDERS:
            record["status"] = "failed"
            failed += 1
            ledger[item_id] = record
            continue
        by_id[item_id] = merge_reedit(original, edited, now)
        record["status"] = "done"
        record["updated_at"] = now
        ledger[item_id] = record
        updated += 1

    if updated:
        backup_dir.mkdir(parents=True, exist_ok=True)
        backup_path = backup_dir / f"reedit_backup_{_now_stamp()}.json"
        write_json_atomic(backup_path, document)
        document["articles"] = [by_id[str(a.get("id"))] for a in articles]
        write_json_atomic(latest_path, document)
        plan["backup"] = str(backup_path)
    write_json_atomic(ledger_path, ledger)
    plan["updated"] = updated
    plan["failed"] = failed
    return {"plan": plan, "updated": updated, "failed": failed}


def rollback(backup_path: Path, target_path: Path) -> dict[str, Any]:
    document = load_latest(backup_path)
    write_json_atomic(target_path, document)
    return {
        "rolled_back_from": str(backup_path),
        "target": str(target_path),
        "articles": len(document["articles"]),
    }


def main(argv: list[str] | None = None) -> int:
    load_dotenv()
    parser = argparse.ArgumentParser(description="Safe limited archive re-edit")
    parser.add_argument("--input", default="public_data/latest.json")
    parser.add_argument("--ledger", default=".work/reedit_ledger.json")
    parser.add_argument("--backup-dir", default=".work")
    parser.add_argument("--limit", type=int, default=5)
    parser.add_argument("--max-attempts", type=int, default=2)
    parser.add_argument("--apply", action="store_true", help="write changes")
    parser.add_argument("--force", action="store_true", help="ignore ledger status")
    parser.add_argument("--rollback", default=None)
    args = parser.parse_args(argv)

    if args.rollback:
        result = rollback(Path(args.rollback), Path(args.input))
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0

    if args.limit < 1 or args.limit > 50:
        print("[fatal] --limit must be between 1 and 50", file=sys.stderr)
        return 2

    try:
        result = run(
            latest_path=Path(args.input),
            ledger_path=Path(args.ledger),
            backup_dir=Path(args.backup_dir),
            limit=args.limit,
            max_attempts=args.max_attempts,
            dry_run=not args.apply,
            force=args.force,
        )
    except (OSError, ValueError, RuntimeError) as exc:
        print(f"[fatal] {exc}", file=sys.stderr)
        return 2
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
