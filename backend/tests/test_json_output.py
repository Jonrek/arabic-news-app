"""اختبارات ملفات النشر JSON والتحقق من المخططات."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

BACKEND = Path(__file__).resolve().parents[1]
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

import publisher  # noqa: E402
from common import make_article_id  # noqa: E402
from validator import (  # noqa: E402
    validate_all,
    validate_app_config,
    validate_latest,
    validate_meta,
    validate_social,
    validate_sources_public,
)

NOW = "2026-11-29T12:00:00Z"


def article(title: str, index: int = 0, provider: str = "gemini") -> dict:
    fallback = provider == "local_fallback"
    return {
        "id": make_article_id("src", f"{title}-{index}"),
        "title": title,
        "content": "نص الخبر المتاح.",
        "summary_ar": "ملخص عربي للخبر.",
        "url": f"https://example.com/{index}",
        "image_url": None,
        "source_id": "src",
        "source_name": "مصدر",
        "source_type": "direct_rss",
        "category": "منوعات" if fallback else "اقتصاد",
        "importance_score": 5 if fallback else 7,
        "published_at": "2026-11-29T08:00:00Z",
        "fetched_at": "2026-11-29T08:30:00Z",
        "classification_provider": provider,
        "classification_status": "fallback" if fallback else "classified",
    }


def social_post(index: int = 0) -> dict:
    return {
        "id": make_article_id("tg", f"منشور-{index}"),
        "title": f"منشور {index}",
        "content": "نص المنشور.",
        "url": f"https://t.me/testchannel/{100 + index}",
        "image_url": None,
        "source_id": "tg",
        "source_name": "قناة",
        "source_type": "telegram_public",
        "published_at": "2026-11-29T09:00:00Z",
        "fetched_at": "2026-11-29T09:30:00Z",
    }


def sources_document() -> dict:
    return {
        "schema_version": 1,
        "retention": {"latest_limit": 200, "social_limit": 200, "retention_days": 60},
        "sources": [
            {
                "id": "src",
                "name": "مصدر",
                "type": "direct_rss",
                "url": "https://example.com/rss",
                "enabled": True,
            },
            {
                "id": "gnews",
                "name": "جوجل",
                "type": "google_news_rss",
                "query": "سوريا",
                "hl": "ar",
                "gl": "SA",
                "ceid": "SA:ar",
                "enabled": True,
            },
            {
                "id": "tg",
                "name": "قناة",
                "type": "telegram_public",
                "channel": "testchannel",
                "enabled": True,
            },
        ],
    }


def state_document() -> dict:
    return {
        "schema_version": 1,
        "generated_at": NOW,
        "articles": [article("خبر أول", 1), article("خبر ثان", 2, "local_fallback")],
        "social": [social_post(1)],
        "stats": {
            "new_articles": 2,
            "new_social": 1,
            "successful_sources": 3,
            "failed_sources": 0,
            "disabled_sources": 0,
        },
    }


class TestPublishAndValidate(unittest.TestCase):
    def test_all_six_files_are_valid(self):
        with tempfile.TemporaryDirectory() as tmp:
            written = publisher.publish(state_document(), sources_document(), tmp, NOW)
            self.assertEqual(
                set(written),
                {
                    "latest.json",
                    "social.json",
                    "meta.json",
                    "app_config.json",
                    "ads_config.json",
                    "sources_public.json",
                },
            )
            report = validate_all(tmp)
            errors = {name: errs for name, errs in report.items() if errs}
            self.assertEqual(errors, {})

    def test_meta_counts_are_actual(self):
        with tempfile.TemporaryDirectory() as tmp:
            publisher.publish(state_document(), sources_document(), tmp, NOW)
            meta = json.loads((Path(tmp) / "meta.json").read_text(encoding="utf-8"))
        self.assertEqual(meta["total_articles"], 2)
        self.assertEqual(meta["classified_articles"], 1)
        self.assertEqual(meta["fallback_articles"], 1)
        self.assertEqual(meta["social_posts"], 1)
        self.assertEqual(meta["new_articles"], 2)
        self.assertEqual(meta["ai_provider_usage"]["gemini"], 1)
        self.assertEqual(meta["ai_provider_usage"]["local_fallback"], 1)
        self.assertEqual(meta["run_status"], "success")

    def test_partial_success_status(self):
        state = state_document()
        state["stats"]["failed_sources"] = 1
        with tempfile.TemporaryDirectory() as tmp:
            publisher.publish(state, sources_document(), tmp, NOW)
            meta = json.loads((Path(tmp) / "meta.json").read_text(encoding="utf-8"))
        self.assertEqual(meta["run_status"], "partial_success")

    def test_failed_status_when_no_source_succeeds(self):
        state = state_document()
        state["stats"]["successful_sources"] = 0
        state["stats"]["failed_sources"] = 3
        with tempfile.TemporaryDirectory() as tmp:
            publisher.publish(state, sources_document(), tmp, NOW)
            meta = json.loads((Path(tmp) / "meta.json").read_text(encoding="utf-8"))
        self.assertEqual(meta["run_status"], "failed")

    def test_app_config_is_not_overwritten(self):
        with tempfile.TemporaryDirectory() as tmp:
            publisher.publish(state_document(), sources_document(), tmp, NOW)
            path = Path(tmp) / "app_config.json"
            custom = json.loads(path.read_text(encoding="utf-8"))
            custom["refresh_interval_minutes"] = 45
            path.write_text(json.dumps(custom, ensure_ascii=False), encoding="utf-8")
            publisher.publish(state_document(), sources_document(), tmp, NOW)
            after = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(after["refresh_interval_minutes"], 45)

    def test_sources_public_has_no_internal_notes(self):
        with tempfile.TemporaryDirectory() as tmp:
            publisher.publish(state_document(), sources_document(), tmp, NOW)
            doc = json.loads(
                (Path(tmp) / "sources_public.json").read_text(encoding="utf-8")
            )
        for source in doc["sources"]:
            self.assertNotIn("note", source)
            self.assertIn("enabled", source)


class TestSchemaRejection(unittest.TestCase):
    def test_invalid_category_is_rejected(self):
        doc = {
            "schema_version": 1,
            "generated_at": NOW,
            "articles": [dict(article("خبر"), category="فنون")],
        }
        self.assertTrue(validate_latest(doc))

    def test_score_out_of_range_is_rejected(self):
        doc = {
            "schema_version": 1,
            "generated_at": NOW,
            "articles": [dict(article("خبر"), importance_score=0)],
        }
        self.assertTrue(validate_latest(doc))

    def test_duplicate_ids_are_rejected(self):
        item = article("خبر")
        doc = {"schema_version": 1, "generated_at": NOW, "articles": [item, item]}
        self.assertTrue(any("duplicated" in error for error in validate_latest(doc)))

    def test_invalid_date_is_rejected(self):
        doc = {
            "schema_version": 1,
            "generated_at": "2026-11-29 12:00",
            "articles": [article("خبر")],
        }
        self.assertTrue(validate_latest(doc))

    def test_invalid_url_is_rejected(self):
        doc = {
            "schema_version": 1,
            "generated_at": NOW,
            "articles": [dict(article("خبر"), url="ftp://example.com/x")],
        }
        self.assertTrue(validate_latest(doc))

    def test_social_requires_social_source_type(self):
        doc = {
            "schema_version": 1,
            "generated_at": NOW,
            "social": [dict(social_post(1), source_type="direct_rss")],
        }
        self.assertTrue(validate_social(doc))

    def test_meta_requires_usage_keys(self):
        doc = {
            "schema_version": 1,
            "last_updated_utc": NOW,
            "run_status": "success",
            "total_articles": 0,
            "new_articles": 0,
            "classified_articles": 0,
            "fallback_articles": 0,
            "social_posts": 0,
            "successful_sources": 0,
            "failed_sources": 0,
            "ai_provider_usage": {},
        }
        self.assertTrue(validate_meta(doc))

    def test_app_config_rejects_bad_interval(self):
        doc = publisher.default_app_config(NOW)
        doc["refresh_interval_minutes"] = 1
        self.assertTrue(validate_app_config(doc))

    def test_sources_public_rejects_bad_url(self):
        doc = {
            "schema_version": 1,
            "sources": [
                {
                    "source_id": "x",
                    "name": "x",
                    "type": "direct_rss",
                    "enabled": True,
                    "url": "javascript:void(0)",
                }
            ],
        }
        self.assertTrue(validate_sources_public(doc))


if __name__ == "__main__":
    unittest.main()
