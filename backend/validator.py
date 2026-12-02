"""التحقق الصارم من ملفات النشر قبل النشر.

الاستخدام: python backend/validator.py public_data
"""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any

from common import (
    CATEGORIES,
    SOCIAL_SOURCE_TYPES,
    SOURCE_TYPES,
    has_arabic,
    is_http_url,
    is_valid_iso_z,
)

SCHEMA_VERSION = 1
AI_PROVIDERS = {"gemini", "groq", "openrouter", "local_fallback"}
CLASSIFICATION_STATUSES = {"classified", "fallback"}
RUN_STATUSES = {"success", "partial_success", "failed"}


def _is_int(value: Any) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _check_str(
    errors: list[str], doc: dict[str, Any], key: str, prefix: str, allow_empty: bool = False
) -> None:
    value = doc.get(key)
    if not isinstance(value, str) or (not allow_empty and not value.strip()):
        errors.append(f"{prefix}.{key} must be a non-empty string")


def _check_date(errors: list[str], doc: dict[str, Any], key: str, prefix: str) -> None:
    if not is_valid_iso_z(doc.get(key)):
        errors.append(f"{prefix}.{key} must be a valid ISO-8601 UTC timestamp")


def _check_unique_ids(errors: list[str], items: list[Any], prefix: str) -> None:
    seen: set[str] = set()
    for index, item in enumerate(items):
        if not isinstance(item, dict):
            errors.append(f"{prefix}[{index}] must be an object")
            continue
        item_id = item.get("id")
        if isinstance(item_id, str):
            if item_id in seen:
                errors.append(f"{prefix}[{index}].id is duplicated: {item_id}")
            seen.add(item_id)


def validate_article(article: Any, prefix: str) -> list[str]:
    errors: list[str] = []
    if not isinstance(article, dict):
        return [f"{prefix} must be an object"]
    for key in ("id", "title", "url", "source_id", "source_name"):
        _check_str(errors, article, key, prefix)
    _check_str(errors, article, "content", prefix, allow_empty=True)
    _check_str(errors, article, "summary_ar", prefix)
    if isinstance(article.get("summary_ar"), str):
        summary = article["summary_ar"].strip()
        if "\n" in summary:
            errors.append(f"{prefix}.summary_ar must be a single line")
        if len(summary) > 400:
            errors.append(f"{prefix}.summary_ar is too long")
        if not has_arabic(summary):
            errors.append(f"{prefix}.summary_ar must be Arabic")
    if not is_http_url(article.get("url")):
        errors.append(f"{prefix}.url must be a valid http(s) URL")
    image = article.get("image_url")
    if image is not None and not is_http_url(image):
        errors.append(f"{prefix}.image_url must be null or a valid http(s) URL")
    if article.get("source_type") not in SOURCE_TYPES:
        errors.append(f"{prefix}.source_type is invalid")
    if article.get("category") not in CATEGORIES:
        errors.append(f"{prefix}.category is invalid: {article.get('category')!r}")
    score = article.get("importance_score")
    if not _is_int(score) or not 1 <= score <= 10:
        errors.append(f"{prefix}.importance_score must be an integer in 1..10")
    _check_date(errors, article, "published_at", prefix)
    _check_date(errors, article, "fetched_at", prefix)
    if article.get("classification_provider") not in AI_PROVIDERS:
        errors.append(f"{prefix}.classification_provider is invalid")
    if article.get("classification_status") not in CLASSIFICATION_STATUSES:
        errors.append(f"{prefix}.classification_status is invalid")
    # الحقول التحريرية اختيارية للتوافق مع البيانات القديمة، لكنها إن وُجدت تُدقّق.
    for key in (
        "title_original",
        "summary_original",
        "editorial_title",
        "editorial_summary",
        "editorial_style",
        "language",
        "editorial_status",
        "editorial_updated_at",
    ):
        value = article.get(key)
        if value is not None and not isinstance(value, str):
            errors.append(f"{prefix}.{key} must be a string when present")
    editorial_title = article.get("editorial_title")
    if isinstance(editorial_title, str) and editorial_title.strip():
        if "\n" in editorial_title:
            errors.append(f"{prefix}.editorial_title must be a single line")
        if len(editorial_title) > 300:
            errors.append(f"{prefix}.editorial_title is too long")
        if not has_arabic(editorial_title):
            errors.append(f"{prefix}.editorial_title must be Arabic")
    editorial_summary = article.get("editorial_summary")
    if isinstance(editorial_summary, str) and editorial_summary.strip():
        if "\n" in editorial_summary:
            errors.append(f"{prefix}.editorial_summary must be a single line")
        if len(editorial_summary) > 400:
            errors.append(f"{prefix}.editorial_summary is too long")
        if not has_arabic(editorial_summary):
            errors.append(f"{prefix}.editorial_summary must be Arabic")
    style = article.get("editorial_style")
    if isinstance(style, str) and style not in {
        "professional_arabic",
        "source_arabic",
        "translated_arabic",
    }:
        errors.append(f"{prefix}.editorial_style is invalid")
    status = article.get("editorial_status")
    if isinstance(status, str) and status not in {
        "pending",
        "processing",
        "done",
        "failed",
    }:
        errors.append(f"{prefix}.editorial_status is invalid")
    return errors


def validate_social_post(post: Any, prefix: str) -> list[str]:
    errors: list[str] = []
    if not isinstance(post, dict):
        return [f"{prefix} must be an object"]
    for key in ("id", "title", "url", "source_id", "source_name"):
        _check_str(errors, post, key, prefix)
    _check_str(errors, post, "content", prefix, allow_empty=True)
    if not is_http_url(post.get("url")):
        errors.append(f"{prefix}.url must be a valid http(s) URL")
    image = post.get("image_url")
    if image is not None and not is_http_url(image):
        errors.append(f"{prefix}.image_url must be null or a valid http(s) URL")
    if post.get("source_type") not in SOCIAL_SOURCE_TYPES:
        errors.append(f"{prefix}.source_type must be a social source type")
    _check_date(errors, post, "published_at", prefix)
    _check_date(errors, post, "fetched_at", prefix)
    return errors


def validate_latest(document: Any) -> list[str]:
    errors: list[str] = []
    if not isinstance(document, dict):
        return ["latest.json must be an object"]
    if document.get("schema_version") != SCHEMA_VERSION:
        errors.append("latest.json.schema_version must be 1")
    _check_date(errors, document, "generated_at", "latest")
    articles = document.get("articles")
    if not isinstance(articles, list):
        return errors + ["latest.json.articles must be a list"]
    _check_unique_ids(errors, articles, "latest.articles")
    for index, article in enumerate(articles):
        errors.extend(validate_article(article, f"latest.articles[{index}]"))
    return errors


def validate_social(document: Any) -> list[str]:
    errors: list[str] = []
    if not isinstance(document, dict):
        return ["social.json must be an object"]
    if document.get("schema_version") != SCHEMA_VERSION:
        errors.append("social.json.schema_version must be 1")
    _check_date(errors, document, "generated_at", "social")
    posts = document.get("social")
    if not isinstance(posts, list):
        return errors + ["social.json.social must be a list"]
    _check_unique_ids(errors, posts, "social.social")
    for index, post in enumerate(posts):
        errors.extend(validate_social_post(post, f"social.social[{index}]"))
    return errors


def validate_meta(document: Any) -> list[str]:
    errors: list[str] = []
    if not isinstance(document, dict):
        return ["meta.json must be an object"]
    if document.get("schema_version") != SCHEMA_VERSION:
        errors.append("meta.json.schema_version must be 1")
    _check_date(errors, document, "last_updated_utc", "meta")
    if document.get("run_status") not in RUN_STATUSES:
        errors.append("meta.json.run_status is invalid")
    for key in (
        "total_articles",
        "new_articles",
        "classified_articles",
        "fallback_articles",
        "social_posts",
        "successful_sources",
        "failed_sources",
    ):
        value = document.get(key)
        if not _is_int(value) or value < 0:
            errors.append(f"meta.json.{key} must be a non-negative integer")
    usage = document.get("ai_provider_usage")
    if not isinstance(usage, dict):
        errors.append("meta.json.ai_provider_usage must be an object")
    else:
        for provider in AI_PROVIDERS:
            value = usage.get(provider)
            if not _is_int(value) or value < 0:
                errors.append(
                    f"meta.json.ai_provider_usage.{provider} must be a non-negative integer"
                )
    return errors


def validate_app_config(document: Any) -> list[str]:
    errors: list[str] = []
    if not isinstance(document, dict):
        return ["app_config.json must be an object"]
    if document.get("schema_version") != SCHEMA_VERSION:
        errors.append("app_config.json.schema_version must be 1")
    if not _is_int(document.get("config_version")) or document.get("config_version") < 1:
        errors.append("app_config.json.config_version must be >= 1")
    _check_date(errors, document, "updated_at", "app_config")
    interval = document.get("refresh_interval_minutes")
    if not _is_int(interval) or not 5 <= interval <= 1440:
        errors.append("app_config.json.refresh_interval_minutes must be 5..1440")
    min_score = document.get("min_importance_score")
    if not _is_int(min_score) or not 1 <= min_score <= 10:
        errors.append("app_config.json.min_importance_score must be 1..10")
    features = document.get("features")
    if not isinstance(features, dict) or not features:
        errors.append("app_config.json.features must be a non-empty object")
    else:
        for key, value in features.items():
            if not isinstance(value, bool):
                errors.append(f"app_config.json.features.{key} must be boolean")
    categories = document.get("categories")
    if not isinstance(categories, list) or not categories:
        errors.append("app_config.json.categories must be a non-empty list")
    else:
        for category in categories:
            if category not in CATEGORIES:
                errors.append(f"app_config.json.categories has invalid value: {category!r}")
    announcements = document.get("announcements")
    if not isinstance(announcements, dict):
        errors.append("app_config.json.announcements must be an object")
    else:
        if not isinstance(announcements.get("enabled"), bool):
            errors.append("app_config.json.announcements.enabled must be boolean")
        if not isinstance(announcements.get("message_ar"), str):
            errors.append("app_config.json.announcements.message_ar must be a string")
    return errors


def validate_ads_config(document: Any) -> list[str]:
    errors: list[str] = []
    if not isinstance(document, dict):
        return ["ads_config.json must be an object"]
    if document.get("schema_version") != SCHEMA_VERSION:
        errors.append("ads_config.json.schema_version must be 1")
    if not isinstance(document.get("enabled"), bool):
        errors.append("ads_config.json.enabled must be boolean")
    if not isinstance(document.get("provider"), str):
        errors.append("ads_config.json.provider must be a string")
    placements = document.get("placements")
    if not isinstance(placements, dict) or not placements:
        errors.append("ads_config.json.placements must be a non-empty object")
    else:
        for key, value in placements.items():
            if not isinstance(value, bool):
                errors.append(f"ads_config.json.placements.{key} must be boolean")
    frequency = document.get("frequency")
    if not isinstance(frequency, dict):
        errors.append("ads_config.json.frequency must be an object")
    else:
        show_after = frequency.get("show_after_articles")
        if not _is_int(show_after) or show_after < 1:
            errors.append("ads_config.json.frequency.show_after_articles must be >= 1")
    return errors


def validate_sources_public(document: Any) -> list[str]:
    errors: list[str] = []
    if not isinstance(document, dict):
        return ["sources_public.json must be an object"]
    if document.get("schema_version") != SCHEMA_VERSION:
        errors.append("sources_public.json.schema_version must be 1")
    sources = document.get("sources")
    if not isinstance(sources, list) or not sources:
        return errors + ["sources_public.json.sources must be a non-empty list"]
    seen: set[str] = set()
    for index, source in enumerate(sources):
        prefix = f"sources_public.sources[{index}]"
        if not isinstance(source, dict):
            errors.append(f"{prefix} must be an object")
            continue
        source_id = source.get("source_id")
        if not isinstance(source_id, str) or not source_id:
            errors.append(f"{prefix}.source_id is required")
        elif source_id in seen:
            errors.append(f"{prefix}.source_id is duplicated")
        else:
            seen.add(source_id)
        if not isinstance(source.get("name"), str) or not source.get("name"):
            errors.append(f"{prefix}.name is required")
        if source.get("type") not in SOURCE_TYPES:
            errors.append(f"{prefix}.type is invalid")
        if not isinstance(source.get("enabled"), bool):
            errors.append(f"{prefix}.enabled must be boolean")
        if not is_http_url(source.get("url")):
            errors.append(f"{prefix}.url must be a valid http(s) URL")
    return errors


VALIDATORS = {
    "latest.json": validate_latest,
    "social.json": validate_social,
    "meta.json": validate_meta,
    "app_config.json": validate_app_config,
    "ads_config.json": validate_ads_config,
    "sources_public.json": validate_sources_public,
}


def validate_all(directory: str | Path) -> dict[str, list[str]]:
    base = Path(directory)
    report: dict[str, list[str]] = {}
    for name, validator in VALIDATORS.items():
        path = base / name
        if not path.is_file():
            report[name] = [f"missing file: {path}"]
            continue
        try:
            with open(path, "r", encoding="utf-8") as handle:
                document = json.load(handle)
        except (OSError, json.JSONDecodeError) as exc:
            report[name] = [f"invalid JSON: {exc}"]
            continue
        report[name] = validator(document)
    return report


def main(argv: list[str] | None = None) -> int:
    args = list(sys.argv[1:] if argv is None else argv)
    directory = args[0] if args else "public_data"
    report = validate_all(directory)
    failed = False
    for name, errors in report.items():
        if errors:
            failed = True
            print(f"[invalid] {name}", file=sys.stderr)
            for error in errors:
                print(f"  - {error}", file=sys.stderr)
        else:
            print(f"[ok] {name}")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
