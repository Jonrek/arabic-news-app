"""اختبارات collector.py — تعمل دون إنترنت (Fixtures + Mock)."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from datetime import datetime, timezone
from pathlib import Path
from unittest import mock

BACKEND = Path(__file__).resolve().parents[1]
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

import collector  # noqa: E402
from common import make_article_id, normalize_url, title_fingerprint  # noqa: E402
from collector import (  # noqa: E402
    CollectorConfig,
    PreviousDataError,
    RunContext,
    collect_all,
    collect_google_news,
    collect_rss,
    load_previous,
    merge_items,
    normalize_raw_item,
    parse_rss_entries,
    parse_telegram_html,
)

FIXTURES = Path(__file__).parent / "fixtures"
FETCHED_AT = "2026-11-29T11:00:00Z"


def rss_bytes() -> bytes:
    return (FIXTURES / "sample_rss.xml").read_bytes()


def atom_bytes() -> bytes:
    return (FIXTURES / "sample_atom.xml").read_bytes()


def telegram_html() -> str:
    return (FIXTURES / "telegram_sample.html").read_text(encoding="utf-8")


def make_config(tmp: str | None = None, **overrides) -> CollectorConfig:
    base = Path(tmp) if tmp else Path(tempfile.mkdtemp(prefix="collector-test-"))
    config = CollectorConfig(
        timeout=5,
        max_bytes=1_000_000,
        latest_limit=200,
        social_limit=200,
        retention_days=60,
        max_google_decode=10,
        public_data_dir=base / "public_data",
        work_dir=base / "work",
    )
    for key, value in overrides.items():
        setattr(config, key, value)
    return config


def rss_source(**overrides):
    source = {
        "id": "test_rss",
        "name": "مصدر اختباري",
        "type": "direct_rss",
        "url": "https://example.com/rss",
        "enabled": True,
    }
    source.update(overrides)
    return source


def make_item(title: str, url: str, source_id: str = "src", **extra):
    item = {
        "id": make_article_id(source_id, title),
        "title": title,
        "content": "نص الخبر",
        "url": url,
        "image_url": None,
        "source_id": source_id,
        "source_name": "مصدر",
        "source_type": "direct_rss",
        "published_at": "2026-11-29T08:00:00Z",
        "fetched_at": FETCHED_AT,
    }
    item.update(extra)
    return item


class TestRssParsing(unittest.TestCase):
    def test_valid_rss(self):
        config = make_config()
        with mock.patch.object(collector, "http_get", return_value=rss_bytes()):
            raw_items = collect_rss(rss_source(), config)
        self.assertEqual(len(raw_items), 3)
        first = normalize_raw_item(raw_items[0], rss_source(), FETCHED_AT)
        self.assertEqual(first["title"], "ارتفاع أسعار الذهب في الأسواق العالمية")
        self.assertNotIn("utm_source", first["url"])
        self.assertNotIn("fbclid", first["url"])
        self.assertIn("id=1", first["url"])
        self.assertEqual(first["image_url"], "https://example.com/img/1.jpg")
        self.assertNotIn("<b>", first["content"])

    def test_empty_rss_is_success(self):
        config = make_config()
        empty = b'<?xml version="1.0"?><rss version="2.0"><channel><title>x</title></channel></rss>'
        with mock.patch.object(collector, "http_get", return_value=empty):
            items = collect_rss(rss_source(), config)
        self.assertEqual(items, [])

    def test_atom_feed(self):
        import feedparser

        feed = feedparser.parse(atom_bytes())
        items = parse_rss_entries(feed, rss_source())
        self.assertEqual(len(items), 2)
        self.assertEqual(items[0]["title"], "افتتاح مستشفى جديد في المدينة")

    def test_missing_published_date_uses_fetched_at(self):
        raw = {
            "title": "خبر بلا تاريخ",
            "content": "نص",
            "url": "https://example.com/no-date",
            "image_url": None,
            "published_at": None,
        }
        item = normalize_raw_item(raw, rss_source(), FETCHED_AT)
        self.assertEqual(item["published_at"], FETCHED_AT)

    def test_invalid_url_is_rejected(self):
        raw = {
            "title": "خبر",
            "content": "نص",
            "url": "javascript:alert(1)",
            "image_url": None,
            "published_at": None,
        }
        self.assertIsNone(normalize_raw_item(raw, rss_source(), FETCHED_AT))

    def test_url_normalization_keeps_identity_params(self):
        self.assertEqual(
            normalize_url("https://www.example.com/a/?id=7&utm_source=x#top"),
            "https://example.com/a?id=7",
        )


class TestGoogleNews(unittest.TestCase):
    GOOGLE_RSS = """<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0"><channel><title>Google News</title>
<item>
  <title>خبر عربي مهم - العربية</title>
  <link>https://news.google.com/rss/articles/CBMiABC123</link>
  <pubDate>Sun, 29 Nov 2026 08:00:00 GMT</pubDate>
  <source url="https://www.alarabiya.net">العربية</source>
</item>
</channel></rss>""".encode("utf-8")

    def google_source(self):
        return {
            "id": "gnews",
            "name": "العربية",
            "type": "google_news_rss",
            "query": "site:alarabiya.net",
            "hl": "ar",
            "gl": "SA",
            "ceid": "SA:ar",
            "enabled": True,
        }

    def test_decode_success(self):
        config = make_config()
        fake_decoder = mock.Mock(
            return_value={"success": True, "decoded_url": "https://example.com/real"}
        )
        with mock.patch.object(collector, "http_get", return_value=self.GOOGLE_RSS):
            with mock.patch.object(collector, "gnewsdecoder", fake_decoder):
                items = collect_google_news(
                    self.google_source(), config, RunContext()
                )
        self.assertEqual(len(items), 1)
        self.assertEqual(items[0]["title"], "خبر عربي مهم")
        self.assertEqual(items[0]["url"], "https://example.com/real")

    def test_decode_failure_keeps_original_url(self):
        config = make_config()
        fake_decoder = mock.Mock(return_value={"success": False})
        with mock.patch.object(collector, "http_get", return_value=self.GOOGLE_RSS):
            with mock.patch.object(collector, "gnewsdecoder", fake_decoder):
                items = collect_google_news(
                    self.google_source(), config, RunContext()
                )
        self.assertEqual(len(items), 1)
        self.assertIn("news.google.com", items[0]["url"])

    def test_decode_budget_is_respected(self):
        config = make_config(max_google_decode=0)
        fake_decoder = mock.Mock(
            return_value={"success": True, "decoded_url": "https://example.com/real"}
        )
        with mock.patch.object(collector, "http_get", return_value=self.GOOGLE_RSS):
            with mock.patch.object(collector, "gnewsdecoder", fake_decoder):
                items = collect_google_news(
                    self.google_source(), config, RunContext()
                )
        fake_decoder.assert_not_called()
        self.assertIn("news.google.com", items[0]["url"])


class TestTelegram(unittest.TestCase):
    def telegram_source(self):
        return {
            "id": "tg_test",
            "name": "قناة اختبارية",
            "type": "telegram_public",
            "channel": "testchannel",
            "enabled": True,
        }

    def test_parses_messages_and_skips_service_and_textless(self):
        items = parse_telegram_html(telegram_html(), self.telegram_source())
        urls = [item["url"] for item in items]
        self.assertIn("https://t.me/testchannel/101", urls)
        self.assertIn("https://t.me/testchannel/102", urls)
        self.assertIn("https://t.me/testchannel/104", urls)
        self.assertNotIn("https://t.me/testchannel/100", urls)
        self.assertNotIn("https://t.me/testchannel/103", urls)

    def test_post_with_image(self):
        items = parse_telegram_html(telegram_html(), self.telegram_source())
        post = next(item for item in items if item["url"].endswith("/101"))
        self.assertEqual(post["image_url"], "https://cdn.example.com/posts/101.jpg")
        self.assertIn("افتتاح طريق", post["content"])
        self.assertEqual(post["published_at"], "2026-11-29T10:00:00+00:00")

    def test_post_without_image(self):
        items = parse_telegram_html(telegram_html(), self.telegram_source())
        post = next(item for item in items if item["url"].endswith("/102"))
        self.assertIsNone(post["image_url"])

    def test_variant_html_uses_link_preview_and_missing_date(self):
        items = parse_telegram_html(telegram_html(), self.telegram_source())
        post = next(item for item in items if item["url"].endswith("/104"))
        self.assertEqual(post["image_url"], "https://cdn.example.com/preview/104.jpg")
        self.assertIsNone(post["published_at"])


class TestIsolationAndDedup(unittest.TestCase):
    def test_one_source_failure_does_not_stop_others(self):
        document = {
            "schema_version": 1,
            "sources": [
                {"id": "bad", "name": "فاشل", "type": "direct_rss", "url": "https://bad.example/rss", "enabled": True},
                {"id": "good", "name": "ناجح", "type": "direct_rss", "url": "https://good.example/rss", "enabled": True},
            ],
        }
        config = make_config()

        def fake_fetch(source, cfg, context):
            if source["id"] == "bad":
                raise RuntimeError("boom")
            return [
                {
                    "title": "خبر جيد",
                    "content": "نص",
                    "url": "https://good.example/1",
                    "image_url": None,
                    "published_at": None,
                }
            ]

        with mock.patch.object(collector, "fetch_source", side_effect=fake_fetch):
            articles, social, stats, _ = collect_all(document, config)
        self.assertEqual(len(articles), 1)
        self.assertEqual(social, [])
        statuses = {item["source_id"]: item["status"] for item in stats}
        self.assertEqual(statuses["bad"], "failed")
        self.assertEqual(statuses["good"], "success")

    def test_duplicate_titles_are_merged(self):
        now = datetime(2026, 11, 29, 12, tzinfo=timezone.utc)
        first = make_item("عنوان مكرر", "https://example.com/a")
        second = make_item("عنوان  مكرر ", "https://example.com/b", source_id="other")
        merged, _ = merge_items([], [first, second], 200, 60, now)
        self.assertEqual(len(merged), 1)

    def test_title_merge_keeps_other_sources(self):
        now = datetime(2026, 11, 29, 12, tzinfo=timezone.utc)
        first = make_item("خبر واحد", "https://example.com/a", source_id="src")
        second = make_item("خبر واحد", "https://example.com/b", source_id="other")
        merged, _ = merge_items([], [first, second], 200, 60, now)
        self.assertEqual(len(merged), 1)
        also = merged[0]["also_reported_by"]
        self.assertEqual(len(also), 1)
        self.assertEqual(also[0]["source_id"], "other")
        self.assertEqual(also[0]["url"], "https://example.com/b")

    def test_duplicate_urls_are_merged(self):
        now = datetime(2026, 11, 29, 12, tzinfo=timezone.utc)
        first = make_item("عنوان أول", "https://example.com/x?utm_source=a")
        second = make_item("عنوان ثان", "https://example.com/x")
        merged, _ = merge_items([], [first, second], 200, 60, now)
        self.assertEqual(len(merged), 1)

    def test_article_id_is_stable(self):
        self.assertEqual(
            make_article_id("aljazeera", "عنوان الخبر"),
            make_article_id("aljazeera", "عنوان الخبر"),
        )
        self.assertNotEqual(
            make_article_id("aljazeera", "عنوان الخبر"),
            make_article_id("bbc", "عنوان الخبر"),
        )

    def test_title_fingerprint_normalizes_arabic(self):
        self.assertEqual(
            title_fingerprint("أخبار  اليوم"),
            title_fingerprint("اخبار اليوم"),
        )


class TestPreviousData(unittest.TestCase):
    def test_loads_previous_published_json(self):
        with tempfile.TemporaryDirectory() as tmp:
            public_dir = Path(tmp) / "public_data"
            public_dir.mkdir()
            (public_dir / "latest.json").write_text(
                json.dumps(
                    {
                        "schema_version": 1,
                        "generated_at": FETCHED_AT,
                        "articles": [make_item("خبر قديم", "https://example.com/old")],
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            (public_dir / "social.json").write_text(
                json.dumps(
                    {"schema_version": 1, "generated_at": FETCHED_AT, "social": []},
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            config = make_config(tmp, public_data_dir=public_dir)
            latest, social, status = load_previous(config)
        self.assertEqual(status["latest"], "loaded")
        self.assertEqual(len(latest["articles"]), 1)
        self.assertEqual(social["social"], [])

    def test_invalid_previous_json_raises(self):
        with tempfile.TemporaryDirectory() as tmp:
            public_dir = Path(tmp) / "public_data"
            public_dir.mkdir()
            (public_dir / "latest.json").write_text("{broken", encoding="utf-8")
            (public_dir / "social.json").write_text(
                '{"schema_version":1,"generated_at":"2026-11-29T08:00:00Z","social":[]}',
                encoding="utf-8",
            )
            config = make_config(tmp, public_data_dir=public_dir)
            with self.assertRaises(PreviousDataError):
                load_previous(config)

    def test_previous_articles_are_kept(self):
        now = datetime(2026, 11, 29, 12, tzinfo=timezone.utc)
        old = make_item(
            "خبر قديم", "https://example.com/old", published_at="2026-11-20T08:00:00Z"
        )
        new = make_item("خبر جديد", "https://example.com/new")
        merged, new_count = merge_items([old], [new], 200, 60, now)
        self.assertEqual(len(merged), 2)
        self.assertEqual(new_count, 1)

    def test_previous_classification_is_preserved(self):
        now = datetime(2026, 11, 29, 12, tzinfo=timezone.utc)
        old = make_item(
            "خبر مصنف",
            "https://example.com/classified",
            category="اقتصاد",
            summary_ar="ملخص سابق.",
            importance_score=8,
            classification_provider="gemini",
            classification_status="classified",
        )
        new = make_item("خبر مصنف", "https://example.com/classified")
        merged, _ = merge_items([old], [new], 200, 60, now)
        self.assertEqual(len(merged), 1)
        self.assertEqual(merged[0]["category"], "اقتصاد")
        self.assertEqual(merged[0]["classification_provider"], "gemini")

    def test_retention_drops_very_old_items(self):
        now = datetime(2026, 11, 29, 12, tzinfo=timezone.utc)
        old = make_item(
            "خبر عتيق", "https://example.com/ancient", published_at="2026-01-01T08:00:00Z"
        )
        new = make_item("خبر جديد", "https://example.com/new")
        merged, _ = merge_items([old], [new], 200, 60, now)
        self.assertEqual([item["title"] for item in merged], ["خبر جديد"])


if __name__ == "__main__":
    unittest.main()
