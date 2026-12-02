"""اختبارات مسار التحرير العربي: الأصل مقابل المحرر وقواعد الدمج."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

BACKEND = Path(__file__).resolve().parents[1]
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

from classifier import (  # noqa: E402
    ClassifierConfig,
    classify_articles,
    local_classify,
    validate_response,
)
from collector import _merge_two  # noqa: E402
from common import make_article_id  # noqa: E402


def base_article(title: str, content: str = "نص الخبر الأصلي") -> dict:
    return {
        "id": make_article_id("src", title),
        "title": title,
        "summary_ar": content,
        "content": content,
        "url": "https://example.com/x",
        "source_id": "src",
        "source_name": "المصدر",
        "source_type": "direct_rss",
        "category": "سياسة",
        "importance_score": 4,
        "published_at": "2026-01-01T00:00:00Z",
        "fetched_at": "2026-01-01T00:00:00Z",
        "image_url": None,
        "classification_provider": "gemini",
        "classification_status": "classified",
    }


class EditorialMergeTests(unittest.TestCase):
    def test_merge_keeps_editorial_title_even_if_source_is_longer(self) -> None:
        old = base_article("عنوان قصير")
        old.update(
            {
                "title": "عنوان تحريري قصير",
                "editorial_title": "عنوان تحريري قصير",
                "editorial_summary": "ملخص تحريري.",
                "title_original": "عنوان قصير",
                "summary_original": "ملخص أصلي",
                "editorial_style": "professional_arabic",
                "editorial_status": "done",
            }
        )
        new = base_article("عنوان المصدر الأصلي الطويل جداً الذي يجب ألا يستبدل التحريري")
        merged = _merge_two(old, new)
        self.assertEqual(merged["title"], "عنوان تحريري قصير")
        self.assertEqual(merged["editorial_title"], "عنوان تحريري قصير")
        self.assertEqual(
            merged["title_original"],
            "عنوان المصدر الأصلي الطويل جداً الذي يجب ألا يستبدل التحريري",
        )
        self.assertTrue(merged["editorial_summary"])

    def test_merge_keeps_original_when_no_editorial_yet(self) -> None:
        old = base_article("عنوان قديم")
        new = base_article("عنوان جديد أطول بكثير من القديم")
        merged = _merge_two(old, new)
        self.assertEqual(merged["title"], "عنوان جديد أطول بكثير من القديم")
        self.assertEqual(merged["title_original"], "عنوان جديد أطول بكثير من القديم")


class EditorialClassifyTests(unittest.TestCase):
    def test_validate_response_accepts_editorial_summary(self) -> None:
        valid, missing = validate_response(
            [
                {
                    "id": "x",
                    "category": "سياسة",
                    "importance_score": 6,
                    "summary_ar": "ملخص عربي.",
                    "editorial_title": "عنوان تحريري عربي",
                    "editorial_summary": "ملخص تحريري عربي.",
                    "editorial_style": "professional_arabic",
                }
            ],
            {"x"},
        )
        self.assertEqual(missing, set())
        self.assertEqual(valid["x"]["editorial_title"], "عنوان تحريري عربي")
        self.assertEqual(valid["x"]["editorial_summary"], "ملخص تحريري عربي.")

    def test_validate_response_falls_back_to_summary_for_editorial_summary(self) -> None:
        valid, _ = validate_response(
            [
                {
                    "id": "x",
                    "category": "سياسة",
                    "importance_score": 6,
                    "summary_ar": "ملخص عربي.",
                    "editorial_title": "عنوان تحريري",
                    "editorial_style": "professional_arabic",
                }
            ],
            {"x"},
        )
        self.assertEqual(valid["x"]["editorial_summary"], "ملخص عربي.")

    def test_local_classify_emits_all_editorial_fields(self) -> None:
        result = local_classify(base_article("خبر اقتصادي عن الدولار والبنك"))
        for key in (
            "editorial_title",
            "editorial_summary",
            "editorial_style",
            "summary_ar",
        ):
            self.assertIn(key, result)
        self.assertIn(result["category"], {"اقتصاد", "منوعات"})

    def test_classify_articles_preserves_original_and_sets_editorial(self) -> None:
        article = base_article("خبر سياسي عن الحكومة والبرلمان")
        article["classification_provider"] = "local_fallback"
        article["classification_status"] = "fallback"
        output, _stats = classify_articles(
            [article], ClassifierConfig(), force=True
        )
        item = output[0]
        self.assertEqual(item["title_original"], "خبر سياسي عن الحكومة والبرلمان")
        self.assertTrue(item["editorial_title"])
        self.assertTrue(item["editorial_summary"])
        self.assertEqual(item["editorial_status"], "done")
        self.assertEqual(item["classification_provider"], "local_fallback")
        self.assertEqual(item["language"], "ar")


if __name__ == "__main__":
    unittest.main()
