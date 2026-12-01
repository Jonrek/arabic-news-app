"""أدوات مشتركة بين collector.py و classifier.py.

كل الدوال هنا نقية أو شبه نقية لتسهيل الاختبار، ولا تعتمد على الشبكة
باستثناء ما هو موثّق صراحة.
"""

from __future__ import annotations

import hashlib
import html as html_module
import os
import re
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from pathlib import Path
from typing import Any, Iterable, Iterator, Sequence
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit

from bs4 import BeautifulSoup

# ---------------------------------------------------------------------------
# ثوابت المجال
# ---------------------------------------------------------------------------

CATEGORIES: tuple[str, ...] = (
    "سياسة",
    "اقتصاد",
    "تقنية",
    "محليات",
    "رياضة",
    "صحة",
    "منوعات",
)

SOURCE_TYPES: tuple[str, ...] = (
    "direct_rss",
    "json_feed",
    "google_news_rss",
    "fetchrss_facebook",
    "telegram_public",
)

SOCIAL_SOURCE_TYPES: frozenset[str] = frozenset(
    {"fetchrss_facebook", "telegram_public"}
)

NEWS_SOURCE_TYPES: frozenset[str] = frozenset({"direct_rss", "json_feed", "google_news_rss"})

# معلمات تتبّع لا تحمل هوية المقال، تُزال قبل بصمة الرابط.
TRACKING_PARAMS: frozenset[str] = frozenset(
    {
        "fbclid",
        "gclid",
        "dclid",
        "gbraid",
        "wbraid",
        "msclkid",
        "yclid",
        "igshid",
        "mc_cid",
        "mc_eid",
        "ref",
        "ref_src",
        "referrer",
        "source",
        "traffic_source",
        "cmpid",
        "oc",
        "smid",
        "smtyp",
        "taid",
        "_ga",
        "_gl",
        "share",
        "sharing",
        "utm",
    }
)

TRACKING_PREFIXES: tuple[str, ...] = ("utm_", "pk_", "mtm_", "hsa_")

ARABIC_RE = re.compile(r"[\u0600-\u06FF]")
DIACRITICS_RE = re.compile(r"[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]")
ZERO_WIDTH_RE = re.compile(r"[\u200B-\u200F\u202A-\u202E\uFEFF]")
WHITESPACE_RE = re.compile(r"\s+")

MAX_TITLE_LEN = 300
MAX_CONTENT_LEN = 4000
MAX_SUMMARY_LEN = 240

USER_AGENT = (
    "ArabicNewsAggregator/1.0 (+https://github.com/arabic-news-app; "
    "contact: news-bot@example.com)"
)


# ---------------------------------------------------------------------------
# الوقت
# ---------------------------------------------------------------------------


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


def to_iso_z(value: datetime) -> str:
    if value.tzinfo is None:
        value = value.replace(tzinfo=timezone.utc)
    return value.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def utcnow_iso() -> str:
    return to_iso_z(utcnow())


def parse_datetime(value: Any) -> datetime | None:
    """يحوّل نصاً/بنية زمن إلى datetime بتوقيت UTC، أو None عند الفشل."""
    if value is None:
        return None
    if isinstance(value, datetime):
        dt = value
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt.astimezone(timezone.utc)
    if isinstance(value, (int, float)):
        try:
            return datetime.fromtimestamp(float(value), tz=timezone.utc)
        except (OverflowError, OSError, ValueError):
            return None
    text = str(value).strip()
    if not text:
        return None
    normalized = text.replace("Z", "+00:00")
    try:
        dt = datetime.fromisoformat(normalized)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt.astimezone(timezone.utc)
    except ValueError:
        pass
    try:
        dt = parsedate_to_datetime(text)
        if dt is None:
            return None
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt.astimezone(timezone.utc)
    except (TypeError, ValueError, IndexError):
        return None


# ---------------------------------------------------------------------------
# النصوص
# ---------------------------------------------------------------------------


def clean_text(value: Any) -> str:
    """يزيل HTML ويفك entities ويوحّد المسافات."""
    if value is None:
        return ""
    text = str(value)
    if not text:
        return ""
    if "<" in text and ">" in text:
        text = BeautifulSoup(text, "html.parser").get_text(" ")
    else:
        text = html_module.unescape(text)
    text = ZERO_WIDTH_RE.sub("", text)
    text = text.replace("\u00a0", " ")
    text = WHITESPACE_RE.sub(" ", text).strip()
    return text


def truncate(text: str, limit: int) -> str:
    if len(text) <= limit:
        return text
    cut = text[: limit + 1]
    if " " in cut:
        cut = cut[: cut.rfind(" ")]
    return cut.rstrip(" ،,.;:") + "…"


def normalize_title_for_hash(title: str) -> str:
    """تطبيع عربي مبسّط لأغراض البصمة فقط (لا يُستخدم للعرض)."""
    text = clean_text(title)
    text = DIACRITICS_RE.sub("", text)
    text = re.sub("[إأآٱ]", "ا", text)
    text = text.replace("ى", "ي").replace("ة", "ه").replace("ؤ", "و").replace("ئ", "ي")
    text = re.sub(r"[^\w\s]", " ", text, flags=re.UNICODE)
    text = re.sub(r"\s+", " ", text).strip().lower()
    return text


def normalize_url(url: str | None) -> str | None:
    """يطبّع الرابط ويحذف معلمات التتبّع فقط، مع الحفاظ على هوية المقال."""
    if not url:
        return None
    raw = str(url).strip()
    if raw.startswith("//"):
        raw = "https:" + raw
    try:
        parts = urlsplit(raw)
    except ValueError:
        return None
    scheme = parts.scheme.lower()
    if scheme not in ("http", "https") or not parts.netloc:
        return None
    netloc = parts.netloc.lower()
    if netloc.startswith("www."):
        netloc = netloc[4:]
    path = re.sub(r"/{2,}", "/", parts.path or "/")
    if path != "/":
        path = path.rstrip("/")
    query_pairs = [
        (k, v)
        for k, v in parse_qsl(parts.query, keep_blank_values=True)
        if k.lower() not in TRACKING_PARAMS
        and not k.lower().startswith(TRACKING_PREFIXES)
    ]
    query_pairs.sort()
    return urlunsplit((scheme, netloc, path, urlencode(query_pairs, doseq=True), ""))


def sha256_hex(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def make_article_id(source_id: str, title: str) -> str:
    """معرّف ثابت لا يتغيّر عند تغيّر الرابط (مثل فك روابط Google News)."""
    basis = f"{source_id}|{normalize_title_for_hash(title)}"
    return sha256_hex(basis)


def url_fingerprint(url: str | None) -> str | None:
    normalized = normalize_url(url)
    return sha256_hex(normalized) if normalized else None


def title_fingerprint(title: str) -> str | None:
    normalized = normalize_title_for_hash(title)
    return sha256_hex(normalized) if normalized else None


def has_arabic(text: str) -> bool:
    return bool(ARABIC_RE.search(text or ""))


def is_valid_iso_z(value: Any) -> bool:
    if not isinstance(value, str) or not value.endswith("Z"):
        return False
    return parse_datetime(value) is not None


def is_http_url(value: Any) -> bool:
    if not isinstance(value, str) or not value:
        return False
    try:
        parts = urlsplit(value)
    except ValueError:
        return False
    return parts.scheme in ("http", "https") and bool(parts.netloc)


# ---------------------------------------------------------------------------
# أدوات عامة
# ---------------------------------------------------------------------------


def chunked(items: Sequence[Any], size: int) -> Iterator[list[Any]]:
    if size <= 0:
        raise ValueError("size must be positive")
    for start in range(0, len(items), size):
        yield list(items[start : start + size])


def safe_error(exc: BaseException, limit: int = 300) -> str:
    text = f"{type(exc).__name__}: {exc}"
    text = re.sub(r"(?i)(api[_-]?key|token|authorization)\s*[=:]\s*\S+", r"\1=***", text)
    return text[:limit]


def load_dotenv(path: str | Path | None = None) -> None:
    """تحميل بسيط لملف .env دون إضافة حزمة خارجية. لا يستبدل متغيرات موجودة."""
    if path is None:
        path = Path(__file__).resolve().parent.parent / ".env"
    env_path = Path(path)
    if not env_path.is_file():
        return
    for line in env_path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, _, value = line.partition("=")
        key = key.strip()
        value = value.strip().strip('"').strip("'")
        if key and key not in os.environ:
            os.environ[key] = value


def env_int(name: str, default: int) -> int:
    try:
        return int(os.environ.get(name, "").strip() or default)
    except ValueError:
        return default


def env_str(name: str, default: str = "") -> str:
    return os.environ.get(name, default).strip() or default


def redact_url(url: str | None) -> str:
    """يخفي أي بيانات اعتماد قد تكون مضمّنة في رابط (احتياط أمني للسجلات)."""
    if not url:
        return ""
    return re.sub(r"//[^/@\s]+@", "//***@", url)


def read_json_file(path: str | Path) -> Any:
    import json

    with open(path, "r", encoding="utf-8") as handle:
        return json.load(handle)


def write_json_atomic(path: str | Path, data: Any) -> None:
    import json
    import tempfile

    target = Path(path)
    target.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(
        prefix=target.name + ".", suffix=".tmp", dir=str(target.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as handle:
            json.dump(data, handle, ensure_ascii=False, indent=2)
            handle.write("\n")
        os.replace(tmp_name, target)
    except BaseException:
        try:
            os.unlink(tmp_name)
        except OSError:
            pass
        raise


def sort_by_published_desc(items: Iterable[dict[str, Any]]) -> list[dict[str, Any]]:
    def key(item: dict[str, Any]) -> tuple[datetime, datetime]:
        published = parse_datetime(item.get("published_at")) or datetime.min.replace(
            tzinfo=timezone.utc
        )
        fetched = parse_datetime(item.get("fetched_at")) or datetime.min.replace(
            tzinfo=timezone.utc
        )
        return (published, fetched)

    return sorted(items, key=key, reverse=True)
