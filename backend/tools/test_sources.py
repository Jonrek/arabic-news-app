#!/usr/bin/env python3
"""?????? ????? ??????? ?????? ?????? ????? JSON/????.

?????????:
  python backend/tools/test_sources.py
  python backend/tools/test_sources.py --json .work/source_test_report.json
"""
from __future__ import annotations

import argparse, json, sys, time
from pathlib import Path
from typing import Any

import feedparser, requests

ROOT = Path(__file__).resolve().parents[2]
BACKEND = ROOT / "backend"
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

from collector import parse_json_feed_items, parse_rss_entries, build_google_news_url, parse_telegram_html  # noqa: E402
from common import is_http_url, normalize_url  # noqa: E402

UA = {"User-Agent": "Mozilla/5.0 (compatible; ArabicNewsSourceTester/1.0)"}


def detect_format(content_type: str, body: bytes, source: dict[str, Any]) -> str:
    ct = (content_type or "").lower()
    head = body.lstrip()[:1]
    if "json" in ct or head == b"{" or source.get("type") == "json_feed":
        try:
            doc = json.loads(body.decode("utf-8", errors="replace"))
            if isinstance(doc, dict) and isinstance(doc.get("items"), list):
                return "json_feed"
            return "json"
        except Exception:
            return "json_invalid"
    if "xml" in ct or "rss" in ct or "atom" in ct or head == b"<":
        f = feedparser.parse(body)
        if getattr(f, "version", ""):
            return f.version
        return "xml"
    if "html" in ct:
        return "html"
    return "unknown"


def parse_items(fmt: str, body: bytes, source: dict[str, Any]) -> tuple[list[dict[str, Any]], str | None]:
    try:
        if source.get("type") == "telegram_public" or fmt == "html":
            html = body.decode("utf-8", errors="replace")
            if "tgme_widget_message" in html:
                return parse_telegram_html(html, source), None
            # try rss/atom inside html? no - report as html
            return [], "html_not_feed"
        if fmt == "json_feed" or source.get("type") == "json_feed":
            doc = json.loads(body.decode("utf-8", errors="replace"))
            return parse_json_feed_items(doc, source), None
        f = feedparser.parse(body)
        entries = list(f.entries or [])
        if not entries and f.bozo:
            return [], str(getattr(f, "bozo_exception", "bozo"))
        return parse_rss_entries(f, source), None
    except Exception as exc:
        return [], str(exc)


def probe(source: dict[str, Any], timeout: int = 20) -> dict[str, Any]:
    url = source.get("url")
    if source.get("type") == "google_news_rss":
        url = build_google_news_url(source)
    result: dict[str, Any] = {
        "id": source.get("id"),
        "name": source.get("name"),
        "type": source.get("type"),
        "enabled": bool(source.get("enabled", True)),
        "url": url,
        "status": "pending",
        "http_status": None,
        "content_type": None,
        "detected_format": None,
        "items": 0,
        "valid_items": 0,
        "invalid_items": 0,
        "duplicate_urls": 0,
        "elapsed_ms": None,
        "error": None,
        "sample_title": None,
    }
    if not url or not is_http_url(url):
        result["status"] = "failed"
        result["error"] = "invalid_or_missing_url"
        return result
    started = time.time()
    try:
        r = requests.get(url, headers=UA, timeout=timeout, allow_redirects=True)
        result["http_status"] = r.status_code
        result["content_type"] = r.headers.get("Content-Type", "")
        result["elapsed_ms"] = int((time.time() - started) * 1000)
        if r.status_code >= 400:
            result["status"] = "failed"
            result["error"] = f"http_{r.status_code}"
            return result
        fmt = detect_format(result["content_type"], r.content, source)
        result["detected_format"] = fmt
        if fmt == "html" and source.get("type") != "telegram_public":
            result["status"] = "failed"
            result["error"] = "html_not_feed"
            return result
        items, parse_error = parse_items(fmt, r.content, source)
        result["items"] = len(items)
        seen = set()
        valid = 0
        for it in items:
            title = (it.get("title") or "").strip()
            link = normalize_url(it.get("url"))
            if title and link:
                valid += 1
                seen.add(link)
                if not result["sample_title"]:
                    result["sample_title"] = title[:120]
        result["valid_items"] = valid
        result["invalid_items"] = max(0, len(items) - valid)
        result["duplicate_urls"] = max(0, len(items) - len(seen))
        if parse_error and valid == 0:
            result["status"] = "failed"
            result["error"] = parse_error[:200]
        elif valid == 0:
            result["status"] = "failed"
            result["error"] = "no_valid_items"
        else:
            result["status"] = "ok"
    except Exception as exc:
        result["elapsed_ms"] = int((time.time() - started) * 1000)
        result["status"] = "failed"
        result["error"] = str(exc)[:200]
    return result


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sources", default=str(BACKEND / "sources.json"))
    ap.add_argument("--json", dest="json_out", default="")
    ap.add_argument("--timeout", type=int, default=20)
    args = ap.parse_args()
    doc = json.loads(Path(args.sources).read_text(encoding="utf-8"))
    results = [probe(s, timeout=args.timeout) for s in doc.get("sources", [])]
    ok = sum(1 for r in results if r["status"] == "ok")
    failed = sum(1 for r in results if r["status"] != "ok")
    print(f"Sources: {len(results)} | ok={ok} | failed={failed}")
    for r in results:
        mark = "OK" if r["status"] == "ok" else "FAIL"
        print(f"[{mark}] {r['id']}: status={r['http_status']} format={r['detected_format']} valid={r['valid_items']} err={r['error']}")
    report = {"summary": {"total": len(results), "ok": ok, "failed": failed}, "results": results}
    if args.json_out:
        out = Path(args.json_out)
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"Wrote {out}")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
