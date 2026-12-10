"""جامع الأخبار: RSS مباشر، Google News، FetchRSS، وTelegram العام.

المبدأ الأساسي: عزل فشل كل مصدر عن البقية، وعدم فقد أي بيانات منشورة سابقاً.
نقطة الدخول: python backend/collector.py
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import time
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any
from urllib.parse import urlencode, urljoin, urlsplit

import feedparser
import requests
from bs4 import BeautifulSoup

from common import (
    MAX_CONTENT_LEN,
    MAX_TITLE_LEN,
    SOCIAL_SOURCE_TYPES,
    SOURCE_TYPES,
    USER_AGENT,
    clean_text,
    has_arabic,
    is_http_url,
    load_dotenv,
    make_article_id,
    normalize_url,
    parse_datetime,
    redact_url,
    safe_error,
    sort_by_published_desc,
    title_fingerprint,
    to_iso_z,
    truncate,
    url_fingerprint,
    utcnow,
    utcnow_iso,
    write_json_atomic,
    env_int,
    env_str,
)

try:  # اختياري: النظام يعمل بدونه (يُحتفظ برابط Google الأصلي).
    from googlenewsdecoder import gnewsdecoder
except Exception:  # pragma: no cover - يعتمد على البيئة
    gnewsdecoder = None


# ---------------------------------------------------------------------------
# استثناءات
# ---------------------------------------------------------------------------


class SourceConfigError(Exception):
    def __init__(self, errors: list[str]):
        super().__init__("; ".join(errors))
        self.errors = errors


class PreviousDataError(Exception):
    pass


class HttpStatusError(Exception):
    def __init__(self, status_code: int):
        super().__init__(f"HTTP {status_code}")
        self.status_code = status_code


class ResponseTooLarge(Exception):
    pass


class FeedParseError(Exception):
    pass


class TelegramParseError(Exception):
    pass


# ---------------------------------------------------------------------------
# الإعدادات
# ---------------------------------------------------------------------------


@dataclass
class CollectorConfig:
    timeout: int = 20
    max_bytes: int = 5_000_000
    latest_limit: int = 200
    social_limit: int = 200
    retention_days: int = 60
    max_google_decode: int = 30
    public_data_base_url: str = ""
    public_data_dir: Path = Path("public_data")
    work_dir: Path = Path(".work")
    sources_path: Path = Path(__file__).resolve().parent / "sources.json"

    @classmethod
    def from_env(cls, args: argparse.Namespace | None = None) -> "CollectorConfig":
        args = args or argparse.Namespace()
        return cls(
            timeout=env_int("HTTP_TIMEOUT", 20),
            max_bytes=env_int("MAX_RESPONSE_BYTES", 5_000_000),
            latest_limit=env_int("LATEST_LIMIT", 200),
            social_limit=env_int("SOCIAL_LIMIT", 200),
            retention_days=env_int("RETENTION_DAYS", 60),
            max_google_decode=env_int("MAX_GOOGLE_DECODE_PER_RUN", 30),
            public_data_base_url=getattr(args, "base_url", None)
            or env_str("PUBLIC_DATA_BASE_URL"),
            public_data_dir=Path(
                getattr(args, "out_dir", None) or env_str("PUBLIC_DATA_DIR", "public_data")
            ),
            work_dir=Path(
                getattr(args, "work_dir", None) or env_str("WORK_DIR", ".work")
            ),
            sources_path=Path(
                getattr(args, "sources", None)
                or Path(__file__).resolve().parent / "sources.json"
            ),
        )


@dataclass
class RunContext:
    known_titles: set[str] = field(default_factory=set)
    decoded_count: int = 0
    decode_failures: int = 0


# ---------------------------------------------------------------------------
# التحقق من sources.json
# ---------------------------------------------------------------------------


def validate_sources(document: Any) -> list[str]:
    errors: list[str] = []
    if not isinstance(document, dict):
        return ["sources.json must be a JSON object"]
    if document.get("schema_version") != 1:
        errors.append("schema_version must be 1")
    retention = document.get("retention", {})
    if not isinstance(retention, dict):
        errors.append("retention must be an object")
    else:
        for key in ("latest_limit", "social_limit", "retention_days"):
            value = retention.get(key)
            if not isinstance(value, int) or isinstance(value, bool) or value <= 0:
                errors.append(f"retention.{key} must be a positive integer")

    sources = document.get("sources")
    if not isinstance(sources, list) or not sources:
        errors.append("sources must be a non-empty list")
        return errors

    seen_ids: set[str] = set()
    fetchrss_enabled = 0
    for index, source in enumerate(sources):
        prefix = f"sources[{index}]"
        if not isinstance(source, dict):
            errors.append(f"{prefix} must be an object")
            continue
        source_id = source.get("id")
        if not isinstance(source_id, str) or not source_id.strip():
            errors.append(f"{prefix}.id is required")
        elif source_id in seen_ids:
            errors.append(f"duplicate source id: {source_id}")
        else:
            seen_ids.add(source_id)
        if not isinstance(source.get("name"), str) or not source.get("name", "").strip():
            errors.append(f"{prefix}.name is required")
        source_type = source.get("type")
        if source_type not in SOURCE_TYPES:
            errors.append(f"{prefix}.type is unknown: {source_type!r}")
            continue
        if not isinstance(source.get("enabled", True), bool):
            errors.append(f"{prefix}.enabled must be a boolean")

        if source_type in ("direct_rss", "fetchrss_facebook"):
            url = source.get("url")
            if not is_http_url(url):
                errors.append(f"{prefix}.url must be a valid http(s) URL")
            if source_type == "fetchrss_facebook" and source.get("enabled", True):
                fetchrss_enabled += 1
        elif source_type == "google_news_rss":
            if not isinstance(source.get("query"), str) or not source.get("query", "").strip():
                errors.append(f"{prefix}.query is required for google_news_rss")
            for key in ("hl", "gl", "ceid"):
                if not isinstance(source.get(key), str) or not source.get(key, "").strip():
                    errors.append(f"{prefix}.{key} is required for google_news_rss")
            if isinstance(source.get("ceid"), str) and ":" not in source["ceid"]:
                errors.append(f"{prefix}.ceid must look like 'SA:ar'")
        elif source_type == "telegram_public":
            channel = source.get("channel")
            if not isinstance(channel, str) or not re.fullmatch(
                r"[A-Za-z0-9_]{3,64}", channel or ""
            ):
                errors.append(f"{prefix}.channel is invalid for telegram_public")

    if fetchrss_enabled > 5:
        errors.append("fetchrss_facebook enabled sources must not exceed 5")
    return errors


def load_sources(path: str | Path) -> dict[str, Any]:
    try:
        with open(path, "r", encoding="utf-8") as handle:
            document = json.load(handle)
    except FileNotFoundError as exc:
        raise SourceConfigError([f"sources file not found: {path}"]) from exc
    except json.JSONDecodeError as exc:
        raise SourceConfigError([f"sources file is not valid JSON: {exc}"]) from exc
    errors = validate_sources(document)
    if errors:
        raise SourceConfigError(errors)
    return document


# ---------------------------------------------------------------------------
# الشبكة
# ---------------------------------------------------------------------------


def http_get(
    url: str,
    config: CollectorConfig,
    session: requests.Session | None = None,
) -> bytes:
    """GET محدود الحجم مع Timeout وUser-Agent واضح."""
    client = session or requests.Session()
    headers = {
        "User-Agent": USER_AGENT,
        "Accept": (
            "application/rss+xml, application/atom+xml, application/xml, "
            "text/xml, text/html;q=0.8, */*;q=0.5"
        ),
        "Accept-Language": "ar,en;q=0.5",
    }
    timeout = (min(10, config.timeout), config.timeout)
    with client.get(
        url, headers=headers, timeout=timeout, stream=True, allow_redirects=True
    ) as response:
        if response.status_code >= 400:
            raise HttpStatusError(response.status_code)
        buffer = bytearray()
        for chunk in response.iter_content(chunk_size=65536):
            if not chunk:
                continue
            buffer.extend(chunk)
            if len(buffer) > config.max_bytes:
                raise ResponseTooLarge(
                    f"response exceeds {config.max_bytes} bytes: {redact_url(url)}"
                )
        return bytes(buffer)


# ---------------------------------------------------------------------------
# RSS
# ---------------------------------------------------------------------------


def entry_published_at(entry: Any) -> str | None:
    for key in ("published_parsed", "updated_parsed", "created_parsed"):
        value = entry.get(key)
        if value:
            try:
                dt = datetime(*value[:6], tzinfo=timezone.utc)
                return to_iso_z(dt)
            except (TypeError, ValueError):
                continue
    for key in ("published", "updated", "created"):
        dt = parse_datetime(entry.get(key))
        if dt:
            return to_iso_z(dt)
    return None


def entry_text(entry: Any) -> str:
    candidates: list[str] = []
    for block in entry.get("content") or []:
        if isinstance(block, dict):
            candidates.append(str(block.get("value") or ""))
    candidates.append(str(entry.get("summary") or ""))
    candidates.append(str(entry.get("description") or ""))
    best = ""
    for candidate in candidates:
        cleaned = clean_text(candidate)
        if len(cleaned) > len(best):
            best = cleaned
    return truncate(best, MAX_CONTENT_LEN)


def extract_entry_image(entry: Any) -> str | None:
    for key in ("media_content", "media_thumbnail"):
        for media in entry.get(key) or []:
            if isinstance(media, dict):
                url = media.get("url")
                if is_http_url(url):
                    return url
    for enclosure in entry.get("enclosures") or []:
        if not isinstance(enclosure, dict):
            continue
        href = enclosure.get("href") or enclosure.get("url")
        media_type = str(enclosure.get("type") or "")
        if is_http_url(href) and (media_type.startswith("image") or not media_type):
            return href
    for link in entry.get("links") or []:
        if isinstance(link, dict) and link.get("rel") == "enclosure":
            href = link.get("href")
            if is_http_url(href) and str(link.get("type") or "").startswith("image"):
                return href
    summary = str(entry.get("summary") or "")
    if "<img" in summary.lower():
        soup = BeautifulSoup(summary, "html.parser")
        image = soup.find("img")
        if image:
            src = image.get("src") or image.get("data-src")
            if src:
                absolute = urljoin(str(entry.get("link") or ""), str(src))
                if is_http_url(absolute):
                    return absolute
    return None


def strip_google_title_suffix(title: str, entry: Any) -> str:
    source_info = entry.get("source")
    publisher = ""
    if isinstance(source_info, dict):
        publisher = clean_text(source_info.get("title"))
    elif isinstance(source_info, str):
        publisher = clean_text(source_info)
    if publisher and title.endswith(" - " + publisher):
        return title[: -(len(publisher) + 3)].strip()
    return title


def normalize_raw_item(
    raw: dict[str, Any], source: dict[str, Any], fetched_at: str
) -> dict[str, Any] | None:
    title = clean_text(raw.get("title"))
    url = normalize_url(raw.get("url"))
    if not title or not url:
        return None
    title = truncate(title, MAX_TITLE_LEN)
    content = truncate(clean_text(raw.get("content")), MAX_CONTENT_LEN)
    published = parse_datetime(raw.get("published_at"))
    fetched_dt = parse_datetime(fetched_at) or utcnow()
    if published is None or published > fetched_dt + timedelta(hours=6):
        published = fetched_dt
    image = raw.get("image_url")
    if not is_http_url(image):
        image = None
    language = str(source.get("language") or ("ar" if has_arabic(title) else "und"))
    # النص الأصلي يُحفظ دائماً قبل أي تحرير، ويُعرض التحريري بجانبه في التطبيق.
    return {
        "id": make_article_id(str(source["id"]), title),
        "title": title,
        "title_original": title,
        "summary_original": content,
        "editorial_title": title,
        "editorial_summary": "",
        "editorial_style": "source_arabic",
        "editorial_status": "pending",
        "language": language,
        "content": content,
        "url": url,
        "image_url": image,
        "source_id": source["id"],
        "source_name": source["name"],
        "source_type": source["type"],
        "published_at": to_iso_z(published),
        "fetched_at": fetched_at,
    }


def parse_rss_entries(feed: Any, source: dict[str, Any]) -> list[dict[str, Any]]:
    items: list[dict[str, Any]] = []
    for entry in feed.get("entries") or []:
        title = clean_text(entry.get("title"))
        link = entry.get("link") or ""
        if source["type"] == "google_news_rss":
            title = strip_google_title_suffix(title, entry)
        if not title or not link:
            continue
        items.append(
            {
                "title": title,
                "content": entry_text(entry),
                "url": link,
                "image_url": extract_entry_image(entry),
                "published_at": entry_published_at(entry),
            }
        )
    return items


def parse_json_feed_items(document: Any, source: dict[str, Any]) -> list[dict[str, Any]]:
    if not isinstance(document, dict):
        raise FeedParseError("json feed must be an object")
    items = document.get("items")
    if not isinstance(items, list):
        raise FeedParseError("json feed.items must be a list")
    out: list[dict[str, Any]] = []
    for item in items:
        if not isinstance(item, dict):
            continue
        title = clean_text(item.get("title") or item.get("summary") or "")
        url = item.get("url") or item.get("external_url") or ""
        content = clean_text(
            item.get("content_text")
            or item.get("summary")
            or item.get("content_html")
            or ""
        )
        image = item.get("image") or item.get("banner_image")
        if not image:
            attachments = item.get("attachments")
            if isinstance(attachments, list):
                for att in attachments:
                    if isinstance(att, dict) and is_http_url(att.get("url")):
                        image = att.get("url")
                        break
        published = item.get("date_published") or item.get("date_modified")
        if title and url:
            out.append(
                {
                    "title": title,
                    "content": content,
                    "url": url,
                    "image_url": image,
                    "published_at": published,
                }
            )
    return out


def collect_json_feed(source: dict[str, Any], config: CollectorConfig) -> list[dict[str, Any]]:
    data = http_get(str(source["url"]), config)
    try:
        document = json.loads(data.decode("utf-8", errors="replace"))
    except json.JSONDecodeError as exc:
        raise FeedParseError(f"invalid json feed: {safe_error(exc)}") from exc
    return parse_json_feed_items(document, source)


def collect_rss(source: dict[str, Any], config: CollectorConfig) -> list[dict[str, Any]]:
    data = http_get(str(source["url"]), config)
    # JSON Feed auto-detect for direct_rss/json_feed with JSON body
    content_head = data.lstrip()[:1]
    if content_head == b"{":
        try:
            document = json.loads(data.decode("utf-8", errors="replace"))
        except Exception:
            document = None
        if isinstance(document, dict) and isinstance(document.get("items"), list) and (
            "version" in document or "feed_url" in document or source.get("type") == "json_feed"
        ):
            return parse_json_feed_items(document, source)
    feed = feedparser.parse(data)
    entries = feed.get("entries") or []
    if not entries:
        if feed.get("bozo"):
            raise FeedParseError(
                f"feed parse error: {safe_error(feed.get('bozo_exception') or 'unknown')}"
            )
        return []
    return parse_rss_entries(feed, source)


# ---------------------------------------------------------------------------
# Google News
# ---------------------------------------------------------------------------


def build_google_news_url(source: dict[str, Any]) -> str:
    query = str(source.get("query") or "").strip()
    params = {
        "q": query,
        "hl": source.get("hl", "ar"),
        "gl": source.get("gl", "SA"),
        "ceid": source.get("ceid", "SA:ar"),
    }
    return "https://news.google.com/rss/search?" + urlencode(params)


def is_google_news_url(url: str | None) -> bool:
    if not url:
        return False
    host = urlsplit(url).netloc.lower()
    return host.endswith("news.google.com")


def decode_google_url(
    url: str, config: CollectorConfig, context: RunContext
) -> str | None:
    if gnewsdecoder is None or not is_google_news_url(url):
        return None
    if context.decoded_count >= config.max_google_decode:
        return None
    try:
        result = gnewsdecoder(url, interval=1, timeout=min(15, config.timeout))
    except Exception:
        context.decode_failures += 1
        return None
    context.decoded_count += 1
    if isinstance(result, dict) and result.get("success") and result.get("decoded_url"):
        decoded = str(result["decoded_url"])
        return decoded if is_http_url(decoded) else None
    context.decode_failures += 1
    return None


def collect_google_news(
    source: dict[str, Any], config: CollectorConfig, context: RunContext
) -> list[dict[str, Any]]:
    data = http_get(build_google_news_url(source), config)
    feed = feedparser.parse(data)
    entries = feed.get("entries") or []
    if not entries:
        if feed.get("bozo"):
            raise FeedParseError(
                f"feed parse error: {safe_error(feed.get('bozo_exception') or 'unknown')}"
            )
        return []
    items: list[dict[str, Any]] = []
    for entry in entries:
        title = strip_google_title_suffix(clean_text(entry.get("title")), entry)
        original = entry.get("link") or ""
        if not title or not original:
            continue
        title_fp = title_fingerprint(title)
        url = original
        if title_fp not in context.known_titles:
            decoded = decode_google_url(original, config, context)
            if decoded:
                url = decoded
        items.append(
            {
                "title": title,
                "content": entry_text(entry),
                "url": url,
                "image_url": extract_entry_image(entry),
                "published_at": entry_published_at(entry),
            }
        )
    return items


# ---------------------------------------------------------------------------
# Telegram العام
# ---------------------------------------------------------------------------


def telegram_url(source: dict[str, Any]) -> str:
    channel = str(source.get("channel") or "").strip()
    return f"https://t.me/s/{channel}"


def parse_telegram_html(html_text: str, source: dict[str, Any]) -> list[dict[str, Any]]:
    """محلل متسامح: يعتمد على data-post أولاً، ثم روابط المنشورات."""
    soup = BeautifulSoup(html_text, "html.parser")
    if not soup.select("div.tgme_widget_message"):
        return []
    items: list[dict[str, Any]] = []
    for node in soup.select("div.tgme_widget_message"):
        classes = node.get("class") or []
        if "service_message" in classes:
            continue
        post_ref = node.get("data-post")
        if not post_ref or "/" not in post_ref:
            continue
        channel, _, post_id = post_ref.partition("/")
        if not channel or not post_id.isdigit():
            continue
        text_node = node.select_one("div.tgme_widget_message_text")
        if text_node is None:
            text_node = node.select_one(".js-message_text")
        if text_node is None:
            continue
        text = clean_text(text_node.get_text("\n"))
        if not text:
            continue
        date_node = node.select_one("time[datetime]")
        published = date_node.get("datetime") if date_node else None
        image: str | None = None
        photo = node.select_one("a.tgme_widget_message_photo_wrap")
        if photo:
            style = str(photo.get("style") or "")
            match = re.search(r"url\(['\"]?(.*?)['\"]?\)", style)
            if match:
                candidate = match.group(1).strip()
                if is_http_url(candidate):
                    image = candidate
        if image is None:
            preview = node.select_one(".tgme_widget_message_link_preview img")
            if preview and is_http_url(preview.get("src")):
                image = str(preview.get("src"))
        first_line = next((line.strip() for line in text.splitlines() if line.strip()), text)
        items.append(
            {
                "title": truncate(first_line, MAX_TITLE_LEN),
                "content": text,
                "url": f"https://t.me/{channel}/{post_id}",
                "image_url": image,
                "published_at": published,
            }
        )
    return items


def collect_telegram(
    source: dict[str, Any], config: CollectorConfig
) -> list[dict[str, Any]]:
    data = http_get(telegram_url(source), config)
    html_text = data.decode("utf-8", errors="replace")
    items = parse_telegram_html(html_text, source)
    if not items and "tgme_widget_message" not in html_text:
        raise TelegramParseError(
            "telegram preview unavailable or HTML structure changed"
        )
    return items


# ---------------------------------------------------------------------------
# الجمع والتوحيد
# ---------------------------------------------------------------------------


def fetch_source(
    source: dict[str, Any],
    config: CollectorConfig,
    context: RunContext,
) -> list[dict[str, Any]]:
    source_type = source["type"]
    if source_type in ("direct_rss", "fetchrss_facebook"):
        return collect_rss(source, config)
    if source_type == "json_feed":
        return collect_json_feed(source, config)
    if source_type == "google_news_rss":
        return collect_google_news(source, config, context)
    if source_type == "telegram_public":
        return collect_telegram(source, config)
    raise ValueError(f"unsupported source type: {source_type}")


def collect_all(
    sources_document: dict[str, Any],
    config: CollectorConfig,
    context: RunContext | None = None,
) -> tuple[list[dict[str, Any]], list[dict[str, Any]], list[dict[str, Any]], str]:
    context = context or RunContext()
    fetched_at = utcnow_iso()
    articles: list[dict[str, Any]] = []
    social: list[dict[str, Any]] = []
    source_stats: list[dict[str, Any]] = []

    for source in sources_document["sources"]:
        if not source.get("enabled", True):
            source_stats.append(
                {
                    "source_id": source.get("id"),
                    "type": source.get("type"),
                    "status": "disabled",
                    "items": 0,
                    "error": None,
                    "duration_ms": 0,
                }
            )
            continue
        started = time.monotonic()
        status = "success"
        error: str | None = None
        count = 0
        try:
            raw_items = fetch_source(source, config, context)
            target = social if source["type"] in SOCIAL_SOURCE_TYPES else articles
            for raw in raw_items:
                try:
                    normalized = normalize_raw_item(raw, source, fetched_at)
                except Exception as exc:  # عنصر واحد لا يُسقط المصدر
                    error = error or safe_error(exc)
                    continue
                if normalized:
                    target.append(normalized)
                    count += 1
        except Exception as exc:
            status = "failed"
            error = safe_error(exc)
        source_stats.append(
            {
                "source_id": source.get("id"),
                "type": source.get("type"),
                "status": status,
                "items": count,
                "error": error,
                "duration_ms": int((time.monotonic() - started) * 1000),
            }
        )
    return articles, social, source_stats, fetched_at


# ---------------------------------------------------------------------------
# تحميل النسخة المنشورة سابقاً
# ---------------------------------------------------------------------------


def _load_previous_file(
    name: str, config: CollectorConfig
) -> tuple[dict[str, Any] | None, str]:
    if config.public_data_base_url:
        url = config.public_data_base_url.rstrip("/") + "/" + name
        try:
            data = http_get(url, config)
        except HttpStatusError as exc:
            if exc.status_code == 404:
                return None, "missing"
            raise PreviousDataError(
                f"failed to load previous {name}: HTTP {exc.status_code}"
            ) from exc
        except Exception as exc:
            raise PreviousDataError(
                f"failed to load previous {name}: {safe_error(exc)}"
            ) from exc
        try:
            document = json.loads(data.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError) as exc:
            raise PreviousDataError(
                f"previous {name} is not valid JSON: {safe_error(exc)}"
            ) from exc
    else:
        path = config.public_data_dir / name
        if not path.is_file():
            return None, "missing"
        try:
            with open(path, "r", encoding="utf-8") as handle:
                document = json.load(handle)
        except (OSError, json.JSONDecodeError) as exc:
            raise PreviousDataError(
                f"previous {name} is not valid JSON: {safe_error(exc)}"
            ) from exc

    if not isinstance(document, dict):
        raise PreviousDataError(f"previous {name} has an invalid structure")
    return document, "loaded"


def load_previous(
    config: CollectorConfig,
) -> tuple[dict[str, Any] | None, dict[str, Any] | None, dict[str, str]]:
    latest, latest_status = _load_previous_file("latest.json", config)
    social, social_status = _load_previous_file("social.json", config)
    return latest, social, {"latest": latest_status, "social": social_status}


# ---------------------------------------------------------------------------
# الدمج وإزالة التكرار
# ---------------------------------------------------------------------------


def _merge_two(old: dict[str, Any], new: dict[str, Any]) -> dict[str, Any]:
    merged = dict(old)
    for key in (
        "category",
        "summary_ar",
        "importance_score",
        "classification_provider",
        "classification_status",
        "title_original",
        "summary_original",
        "editorial_title",
        "editorial_summary",
        "editorial_style",
        "editorial_status",
        "editorial_updated_at",
        "language",
    ):
        if not merged.get(key) and new.get(key):
            merged[key] = new[key]
    new_title = clean_text(new.get("title"))
    old_original_title = clean_text(merged.get("title_original"))
    if new_title and len(new_title) > len(old_original_title):
        merged["title_original"] = new_title
    new_content = str(new.get("content") or "")
    if len(new_content) > len(str(merged.get("content") or "")):
        merged["content"] = new_content
        if not merged.get("summary_original") or len(new_content) > len(
            str(merged.get("summary_original") or "")
        ):
            merged["summary_original"] = clean_text(new_content)
    # لا نستبدل العنوان التحريري بعنوان المصدر الأطول.
    if not merged.get("editorial_title") and new_title and len(new_title) > len(
        str(merged.get("title") or "")
    ):
        merged["title"] = new_title
    elif merged.get("editorial_title"):
        merged["title"] = merged["editorial_title"]
    if not merged.get("image_url") and new.get("image_url"):
        merged["image_url"] = new["image_url"]
    if is_google_news_url(merged.get("url")) and not is_google_news_url(new.get("url")):
        merged["url"] = new["url"]
    elif not merged.get("url") and new.get("url"):
        merged["url"] = new["url"]
    if not merged.get("published_at") and new.get("published_at"):
        merged["published_at"] = new["published_at"]
    old_fetched = parse_datetime(merged.get("fetched_at")) or datetime.min.replace(
        tzinfo=timezone.utc
    )
    new_fetched = parse_datetime(new.get("fetched_at")) or datetime.min.replace(
        tzinfo=timezone.utc
    )
    if new_fetched > old_fetched:
        merged["fetched_at"] = new["fetched_at"]
    # عند الدمج بالعنوان فقط يبقى مصدر واحد. نحتفظ بباقي المصادر بدل فقدانها.
    old_url = str(old.get("url") or "")
    new_url = str(new.get("url") or "")
    new_source = new.get("source_id")
    if (
        old_url
        and new_url
        and url_fingerprint(old_url) != url_fingerprint(new_url)
        and new_source
        and new_source != merged.get("source_id")
    ):
        also = merged.get("also_reported_by")
        if not isinstance(also, list):
            also = []
        if not any(
            isinstance(entry, dict) and entry.get("url") == new_url for entry in also
        ):
            also.append(
                {
                    "source_id": new_source,
                    "source_name": new.get("source_name"),
                    "url": new_url,
                }
            )
            merged["also_reported_by"] = also[:5]
    return merged


def merge_items(
    previous: list[dict[str, Any]],
    new_items: list[dict[str, Any]],
    limit: int,
    retention_days: int,
    now: datetime | None = None,
) -> tuple[list[dict[str, Any]], int]:
    """يدمج بثلاثة مفاتيح (id/URL/العنوان) ويعيد العناصر + عدد الجديد."""
    now = now or utcnow()
    merged: dict[str, dict[str, Any]] = {}
    by_url: dict[str, str] = {}
    by_title: dict[str, str] = {}

    def find(item: dict[str, Any]) -> str | None:
        item_id = item.get("id")
        if isinstance(item_id, str) and item_id in merged:
            return item_id
        url_fp = url_fingerprint(item.get("url"))
        if url_fp and url_fp in by_url:
            return by_url[url_fp]
        title_fp = title_fingerprint(str(item.get("title") or ""))
        if title_fp and title_fp in by_title:
            return by_title[title_fp]
        return None

    def register(item: dict[str, Any]) -> None:
        item_id = str(item["id"])
        merged[item_id] = item
        url_fp = url_fingerprint(item.get("url"))
        if url_fp:
            by_url[url_fp] = item_id
        title_fp = title_fingerprint(str(item.get("title") or ""))
        if title_fp:
            by_title[title_fp] = item_id

    for item in list(previous) + list(new_items):
        existing_id = find(item)
        if existing_id:
            merged[existing_id] = _merge_two(merged[existing_id], item)
        else:
            register(item)

    cutoff = now - timedelta(days=retention_days)
    kept: list[dict[str, Any]] = []
    for item in merged.values():
        published = parse_datetime(item.get("published_at"))
        if published and published < cutoff:
            continue
        kept.append(item)
    kept = sort_by_published_desc(kept)[:limit]

    previous_keys: set[str] = set()
    for item in previous:
        for value in (
            item.get("id"),
            url_fingerprint(item.get("url")),
            title_fingerprint(str(item.get("title") or "")),
        ):
            if value:
                previous_keys.add(str(value))
    new_count = 0
    for item in kept:
        keys = {
            item.get("id"),
            url_fingerprint(item.get("url")),
            title_fingerprint(str(item.get("title") or "")),
        }
        if not (keys & previous_keys):
            new_count += 1
    return kept, new_count


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------


def build_state(
    articles: list[dict[str, Any]],
    social: list[dict[str, Any]],
    source_stats: list[dict[str, Any]],
    fetched_at: str,
    new_articles: int,
    new_social: int,
    previous_status: dict[str, str],
) -> dict[str, Any]:
    return {
        "schema_version": 1,
        "generated_at": fetched_at,
        "articles": articles,
        "social": social,
        "stats": {
            "source_stats": source_stats,
            "new_articles": new_articles,
            "new_social": new_social,
            "previous_status": previous_status,
            "successful_sources": sum(
                1 for item in source_stats if item["status"] == "success"
            ),
            "failed_sources": sum(
                1 for item in source_stats if item["status"] == "failed"
            ),
            "disabled_sources": sum(
                1 for item in source_stats if item["status"] == "disabled"
            ),
        },
    }


def main(argv: list[str] | None = None) -> int:
    load_dotenv()
    parser = argparse.ArgumentParser(description="Arabic news collector")
    parser.add_argument("--sources", default=None, help="path to sources.json")
    parser.add_argument("--out-dir", default=None, help="public data directory")
    parser.add_argument("--work-dir", default=None, help="work directory")
    parser.add_argument("--base-url", default=None, help="previous public data base URL")
    parser.add_argument(
        "--check-sources",
        action="store_true",
        help="validate sources.json and exit",
    )
    args = parser.parse_args(argv)

    config = CollectorConfig.from_env(args)
    try:
        document = load_sources(config.sources_path)
    except SourceConfigError as exc:
        for error in exc.errors:
            print(f"[sources] {error}", file=sys.stderr)
        return 2
    if args.check_sources:
        print(f"[sources] ok: {len(document['sources'])} sources")
        return 0

    retention = document.get("retention", {})
    config.latest_limit = int(retention.get("latest_limit", config.latest_limit))
    config.social_limit = int(retention.get("social_limit", config.social_limit))
    config.retention_days = int(retention.get("retention_days", config.retention_days))

    try:
        previous_latest, previous_social, previous_status = load_previous(config)
    except PreviousDataError as exc:
        print(f"[fatal] {exc}", file=sys.stderr)
        print(
            "[fatal] لن يتم نشر نسخة ناقصة فوق البيانات السابقة. توقف التشغيل.",
            file=sys.stderr,
        )
        return 2

    previous_articles = list((previous_latest or {}).get("articles") or [])
    previous_social_items = list((previous_social or {}).get("social") or [])

    context = RunContext()
    for item in previous_articles + previous_social_items:
        fp = title_fingerprint(str(item.get("title") or ""))
        if fp:
            context.known_titles.add(fp)

    articles, social, source_stats, fetched_at = collect_all(document, config, context)

    merged_articles, new_articles = merge_items(
        previous_articles, articles, config.latest_limit, config.retention_days
    )
    merged_social, new_social = merge_items(
        previous_social_items, social, config.social_limit, config.retention_days
    )

    state = build_state(
        merged_articles,
        merged_social,
        source_stats,
        fetched_at,
        new_articles,
        new_social,
        previous_status,
    )
    state["google_decode"] = {
        "decoded": context.decoded_count,
        "failures": context.decode_failures,
    }

    work_file = config.work_dir / "collected.json"
    write_json_atomic(work_file, state)

    summary = {
        "articles": len(merged_articles),
        "social": len(merged_social),
        "new_articles": new_articles,
        "new_social": new_social,
        "successful_sources": state["stats"]["successful_sources"],
        "failed_sources": state["stats"]["failed_sources"],
        "disabled_sources": state["stats"]["disabled_sources"],
        "previous": previous_status,
        "google_decode": state["google_decode"],
        "state_file": str(work_file),
    }
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    for stat in source_stats:
        if stat["status"] == "failed":
            print(
                f"[source-failed] {stat['source_id']}: {stat['error']}",
                file=sys.stderr,
            )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
