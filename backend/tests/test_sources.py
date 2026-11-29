"""اختبارات إعداد المصادر."""

from __future__ import annotations

import copy
import sys
import unittest
from pathlib import Path

BACKEND = Path(__file__).resolve().parents[1]
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

import collector  # noqa: E402
from collector import build_google_news_url, load_sources, validate_sources  # noqa: E402

SOURCES_PATH = BACKEND / "sources.json"


class TestSourcesFile(unittest.TestCase):
    def test_real_sources_file_is_valid(self):
        document = load_sources(SOURCES_PATH)
        self.assertEqual(document["schema_version"], 1)
        self.assertTrue(document["sources"])

    def test_all_four_types_are_present(self):
        document = load_sources(SOURCES_PATH)
        types = {source["type"] for source in document["sources"]}
        self.assertEqual(
            types,
            {
                "direct_rss",
                "google_news_rss",
                "fetchrss_facebook",
                "telegram_public",
            },
        )

    def test_source_ids_are_unique(self):
        document = load_sources(SOURCES_PATH)
        ids = [source["id"] for source in document["sources"]]
        self.assertEqual(len(ids), len(set(ids)))

    def test_fetchrss_limit(self):
        document = load_sources(SOURCES_PATH)
        enabled = [
            source
            for source in document["sources"]
            if source["type"] == "fetchrss_facebook" and source.get("enabled")
        ]
        self.assertLessEqual(len(enabled), 5)

    def test_google_url_contains_required_params(self):
        document = load_sources(SOURCES_PATH)
        source = next(
            item for item in document["sources"] if item["type"] == "google_news_rss"
        )
        url = build_google_news_url(source)
        self.assertIn("hl=ar", url)
        self.assertIn("gl=", url)
        self.assertIn("ceid=", url)
        self.assertIn("news.google.com/rss/search", url)


class TestSourcesValidation(unittest.TestCase):
    def base_document(self):
        return {
            "schema_version": 1,
            "retention": {
                "latest_limit": 200,
                "social_limit": 200,
                "retention_days": 60,
            },
            "sources": [
                {
                    "id": "ok",
                    "name": "مصدر",
                    "type": "direct_rss",
                    "url": "https://example.com/rss",
                    "enabled": True,
                }
            ],
        }

    def test_rejects_unknown_type(self):
        document = self.base_document()
        document["sources"][0]["type"] = "scraper"
        errors = validate_sources(document)
        self.assertTrue(any("unknown" in error for error in errors))

    def test_rejects_duplicate_ids(self):
        document = self.base_document()
        document["sources"].append(copy.deepcopy(document["sources"][0]))
        errors = validate_sources(document)
        self.assertTrue(any("duplicate source id" in error for error in errors))

    def test_rejects_invalid_url(self):
        document = self.base_document()
        document["sources"][0]["url"] = "not-a-url"
        errors = validate_sources(document)
        self.assertTrue(any("valid http(s) URL" in error for error in errors))

    def test_rejects_more_than_five_fetchrss(self):
        document = self.base_document()
        document["sources"] = []
        for index in range(6):
            document["sources"].append(
                {
                    "id": f"fb{index}",
                    "name": f"صفحة {index}",
                    "type": "fetchrss_facebook",
                    "url": f"https://fetchrss.com/feed/{index}.rss",
                    "enabled": True,
                }
            )
        errors = validate_sources(document)
        self.assertTrue(any("must not exceed 5" in error for error in errors))

    def test_rejects_google_source_without_ceid(self):
        document = self.base_document()
        document["sources"] = [
            {
                "id": "gnews",
                "name": "جوجل",
                "type": "google_news_rss",
                "query": "سوريا",
                "hl": "ar",
                "gl": "SA",
                "enabled": True,
            }
        ]
        errors = validate_sources(document)
        self.assertTrue(any("ceid" in error for error in errors))

    def test_rejects_telegram_invalid_channel(self):
        document = self.base_document()
        document["sources"] = [
            {
                "id": "tg",
                "name": "تيليغرام",
                "type": "telegram_public",
                "channel": "bad channel!",
                "enabled": True,
            }
        ]
        errors = validate_sources(document)
        self.assertTrue(any("channel is invalid" in error for error in errors))


if __name__ == "__main__":
    unittest.main()
