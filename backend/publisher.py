"""توليد ملفات النشر JSON بشكل ذرّي وآمن."""

from __future__ import annotations

from pathlib import Path
from typing import Any

from common import CATEGORIES, write_json_atomic
from collector import build_google_news_url

SCHEMA_VERSION = 1


def default_app_config(now: str) -> dict[str, Any]:
    return {
        "schema_version": SCHEMA_VERSION,
        "config_version": 1,
        "updated_at": now,
        "refresh_interval_minutes": 30,
        "min_importance_score": 2,
        "features": {
            "social_feed": True,
            "bookmarks": True,
            "personalization": True,
            "priority_keywords": True,
        },
        "categories": list(CATEGORIES),
        "announcements": {
            "enabled": False,
            "message_ar": "",
        },
    }


def default_ads_config() -> dict[str, Any]:
    return {
        "schema_version": SCHEMA_VERSION,
        "enabled": False,
        "provider": "none",
        "placements": {
            "home_feed": False,
            "article_between_items": False,
            "social_feed": False,
        },
        "frequency": {
            "show_after_articles": 8,
        },
    }


def public_url_for_source(source: dict[str, Any]) -> str:
    source_type = source.get("type")
    if source_type == "google_news_rss":
        return build_google_news_url(source)
    if source_type == "telegram_public":
        return f"https://t.me/s/{source.get('channel', '')}"
    return str(source.get("url") or "")


def build_sources_public(sources_document: dict[str, Any]) -> dict[str, Any]:
    entries: list[dict[str, Any]] = []
    for source in sources_document.get("sources", []):
        if source.get("type") not in (
            "direct_rss",
            "json_feed",
            "google_news_rss",
            "fetchrss_facebook",
            "telegram_public",
        ):
            continue
        entry = {
                "source_id": source.get("id"),
                "name": source.get("name"),
                "type": source.get("type"),
                "enabled": bool(source.get("enabled", True)),
                "url": public_url_for_source(source),
                "region": source.get("region"),
                "language": source.get("language", "ar"),
            }
        if source.get("default_category"):
            entry["default_category"] = source.get("default_category")
        if source.get("country"):
            entry["country"] = source.get("country")
        if source.get("region_label"):
            entry["region_label"] = source.get("region_label")
        if source.get("status"):
            entry["status"] = source.get("status")
        if source.get("is_aggregator"):
            entry["is_aggregator"] = True
        entries.append(entry)
    return {"schema_version": SCHEMA_VERSION, "sources": entries}


def build_meta(
    articles: list[dict[str, Any]],
    social: list[dict[str, Any]],
    stats: dict[str, Any],
    now: str,
) -> dict[str, Any]:
    usage = {"gemini": 0, "groq": 0, "openrouter": 0, "local_fallback": 0}
    classified = 0
    fallback = 0
    for article in articles:
        provider = str(article.get("classification_provider") or "")
        if provider in usage:
            usage[provider] += 1
        if provider == "local_fallback":
            fallback += 1
        elif provider:
            classified += 1
    failed = int(stats.get("failed_sources", 0))
    successful = int(stats.get("successful_sources", 0))
    if failed == 0:
        run_status = "success"
    elif successful == 0:
        # لا مصدر نجح: التشغيل فاشل حتى لو بقيت بيانات قديمة معروضة.
        run_status = "failed"
    else:
        run_status = "partial_success"
    return {
        "schema_version": SCHEMA_VERSION,
        "last_updated_utc": now,
        "run_status": run_status,
        "total_articles": len(articles),
        "new_articles": int(stats.get("new_articles", 0)),
        "classified_articles": classified,
        "fallback_articles": fallback,
        "social_posts": len(social),
        "successful_sources": successful,
        "failed_sources": failed,
        "ai_provider_usage": usage,
    }


def build_latest(articles: list[dict[str, Any]], now: str) -> dict[str, Any]:
    return {
        "schema_version": SCHEMA_VERSION,
        "generated_at": now,
        "articles": articles,
    }


def build_social(social: list[dict[str, Any]], now: str) -> dict[str, Any]:
    return {
        "schema_version": SCHEMA_VERSION,
        "generated_at": now,
        "social": social,
    }


def publish(
    state: dict[str, Any],
    sources_document: dict[str, Any],
    out_dir: str | Path,
    now: str | None = None,
) -> dict[str, Path]:
    """يكتب الملفات الستة. app_config/ads_config لا يُستبدلان إن وُجدا."""
    now = now or str(state.get("generated_at") or "")
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    articles = list(state.get("articles") or [])
    social = list(state.get("social") or [])
    stats = dict(state.get("stats") or {})

    written: dict[str, Path] = {}
    files = {
        "latest.json": build_latest(articles, now),
        "social.json": build_social(social, now),
        "meta.json": build_meta(articles, social, stats, now),
        "sources_public.json": build_sources_public(sources_document),
    }
    for name, payload in files.items():
        path = out / name
        write_json_atomic(path, payload)
        written[name] = path

    for name, factory in (
        ("app_config.json", lambda: default_app_config(now)),
        ("ads_config.json", default_ads_config),
    ):
        path = out / name
        if not path.exists():
            write_json_atomic(path, factory())
        written[name] = path
    return written
