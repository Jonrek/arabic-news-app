"""اختبارات classifier.py — كل الشبكة مُحاكاة (Mock)، بلا مفاتيح حقيقية."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path
from unittest import mock

BACKEND = Path(__file__).resolve().parents[1]
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

import classifier  # noqa: E402
from classifier import (  # noqa: E402
    ClassifierConfig,
    ProviderError,
    classify_articles,
    classify_batch,
    http_post_json,
    local_classify,
    parse_json_array,
    validate_response,
)
from common import make_article_id  # noqa: E402


def make_article(title: str, content: str = "نص الخبر", index: int = 0) -> dict:
    return {
        "id": make_article_id("src", f"{title}-{index}"),
        "title": f"{title}-{index}",
        "content": content,
        "url": f"https://example.com/{index}",
        "image_url": None,
        "source_id": "src",
        "source_name": "مصدر",
        "source_type": "direct_rss",
        "published_at": "2026-11-29T08:00:00Z",
        "fetched_at": "2026-11-29T08:30:00Z",
    }


def result_for(article: dict, category: str = "اقتصاد", score: int = 7) -> dict:
    return {
        "id": article["id"],
        "category": category,
        "importance_score": score,
        "summary_ar": "ملخص عربي صحيح للخبر.",
    }


def config(**overrides) -> ClassifierConfig:
    base = ClassifierConfig(
        gemini_key="test-gemini-key",
        gemini_model="gemini-test",
        batch_size=30,
        batch_size_on_429=15,
        max_retries=0,
        timeout=5,
    )
    for key, value in overrides.items():
        setattr(base, key, value)
    return base


class TestProviderFallback(unittest.TestCase):
    def test_gemini_success(self):
        article = make_article("خبر")
        with mock.patch.object(
            classifier, "classify_with_gemini", return_value=[result_for(article)]
        ) as gemini:
            articles, stats = classify_articles([article], config())
        self.assertEqual(gemini.call_count, 1)
        self.assertEqual(articles[0]["classification_provider"], "gemini")
        self.assertEqual(articles[0]["classification_status"], "classified")
        self.assertEqual(stats["providers"]["gemini"], 1)

    def test_gemini_429_falls_back_to_local(self):
        article = make_article("خبر")
        with mock.patch.object(
            classifier,
            "classify_with_gemini",
            side_effect=ProviderError("gemini", "http_429"),
        ):
            articles, stats = classify_articles([article], config())
        self.assertEqual(articles[0]["classification_provider"], "local_fallback")
        self.assertTrue(
            any(error["kind"] == "http_429" for error in stats["errors"])
        )

    def test_gemini_403_falls_back_to_local(self):
        article = make_article("خبر")
        with mock.patch.object(
            classifier,
            "classify_with_gemini",
            side_effect=ProviderError("gemini", "http_403"),
        ):
            articles, _ = classify_articles([article], config())
        self.assertEqual(articles[0]["classification_provider"], "local_fallback")

    def test_gemini_invalid_json_falls_back_to_local(self):
        article = make_article("خبر")
        with mock.patch.object(
            classifier,
            "classify_with_gemini",
            side_effect=ProviderError("gemini", "invalid_json"),
        ):
            articles, _ = classify_articles([article], config())
        self.assertEqual(articles[0]["classification_provider"], "local_fallback")

    def test_groq_succeeds_after_gemini_failure(self):
        article = make_article("خبر")
        cfg = config(groq_key="test-groq-key")
        with mock.patch.object(
            classifier,
            "classify_with_gemini",
            side_effect=ProviderError("gemini", "http_403"),
        ):
            with mock.patch.object(
                classifier, "classify_with_groq", return_value=[result_for(article)]
            ):
                articles, _ = classify_articles([article], cfg)
        self.assertEqual(articles[0]["classification_provider"], "groq")

    def test_openrouter_succeeds_after_groq_failure(self):
        article = make_article("خبر")
        cfg = config(groq_key="g", openrouter_key="o")
        with mock.patch.object(
            classifier,
            "classify_with_gemini",
            side_effect=ProviderError("gemini", "http_429"),
        ):
            with mock.patch.object(
                classifier,
                "classify_with_groq",
                side_effect=ProviderError("groq", "http_404"),
            ):
                with mock.patch.object(
                    classifier,
                    "classify_with_openrouter",
                    return_value=[result_for(article)],
                ):
                    articles, _ = classify_articles([article], cfg)
        self.assertEqual(articles[0]["classification_provider"], "openrouter")

    def test_all_providers_fail_uses_local(self):
        article = make_article("خبر")
        cfg = config(groq_key="g", openrouter_key="o")
        with mock.patch.object(
            classifier,
            "classify_with_gemini",
            side_effect=ProviderError("gemini", "http_500"),
        ):
            with mock.patch.object(
                classifier,
                "classify_with_groq",
                side_effect=ProviderError("groq", "timeout"),
            ):
                with mock.patch.object(
                    classifier,
                    "classify_with_openrouter",
                    side_effect=ProviderError("openrouter", "http_404"),
                ):
                    articles, stats = classify_articles([article], cfg)
        self.assertEqual(articles[0]["classification_provider"], "local_fallback")
        self.assertEqual(articles[0]["classification_status"], "fallback")
        self.assertEqual(stats["providers"]["local_fallback"], 1)


class TestLocalClassifier(unittest.TestCase):
    def test_local_classifier_without_keys(self):
        article = make_article(
            "ارتفاع مؤشر البورصة والبنك المركزي",
            "سجلت البورصة ارتفاعاً بعد قرار البنك المركزي.",
        )
        articles, stats = classify_articles([article], config(gemini_key=""))
        self.assertEqual(articles[0]["category"], "اقتصاد")
        self.assertEqual(articles[0]["classification_provider"], "local_fallback")
        self.assertGreaterEqual(articles[0]["importance_score"], 5)
        self.assertLessEqual(articles[0]["importance_score"], 10)
        self.assertTrue(articles[0]["summary_ar"].endswith("."))

    def test_local_classifier_default_category(self):
        article = make_article("عنوان محايد تماماً", "نص محايد.")
        result = local_classify(article)
        self.assertEqual(result["category"], "منوعات")
        self.assertEqual(result["importance_score"], 5)

    def test_sports_keywords(self):
        article = make_article("دوري كرة القدم: مباراة مهمة", "فاز المنتخب في المباراة.")
        result = local_classify(article)
        self.assertEqual(result["category"], "رياضة")


class TestResponseValidation(unittest.TestCase):
    def test_invalid_category_is_rejected(self):
        article = make_article("خبر")
        raw = [dict(result_for(article), category="فنون")]
        valid, missing = validate_response(raw, {article["id"]})
        self.assertEqual(valid, {})
        self.assertEqual(missing, {article["id"]})

    def test_score_out_of_range_is_rejected(self):
        article = make_article("خبر")
        raw = [dict(result_for(article), importance_score=11)]
        valid, missing = validate_response(raw, {article["id"]})
        self.assertEqual(valid, {})
        self.assertEqual(missing, {article["id"]})

    def test_missing_item_is_reported(self):
        first = make_article("خبر أول", index=1)
        second = make_article("خبر ثان", index=2)
        raw = [result_for(first)]
        valid, missing = validate_response(raw, {first["id"], second["id"]})
        self.assertIn(first["id"], valid)
        self.assertEqual(missing, {second["id"]})

    def test_duplicate_id_is_rejected(self):
        article = make_article("خبر")
        raw = [result_for(article), result_for(article)]
        with self.assertRaises(ProviderError):
            validate_response(raw, {article["id"]})

    def test_non_arabic_summary_is_rejected(self):
        article = make_article("خبر")
        raw = [dict(result_for(article), summary_ar="hello world")]
        valid, missing = validate_response(raw, {article["id"]})
        self.assertEqual(valid, {})
        self.assertEqual(missing, {article["id"]})

    def test_summary_gets_terminal_period(self):
        article = make_article("خبر")
        raw = [dict(result_for(article), summary_ar="ملخص بلا نقطة")]
        valid, _ = validate_response(raw, {article["id"]})
        self.assertTrue(valid[article["id"]]["summary_ar"].endswith("."))

    def test_unknown_ids_are_ignored(self):
        article = make_article("خبر")
        raw = [result_for(article), {"id": "unknown", "category": "سياسة", "importance_score": 5, "summary_ar": "ملخص عربي."}]
        valid, missing = validate_response(raw, {article["id"]})
        self.assertEqual(missing, set())
        self.assertNotIn("unknown", valid)

    def test_parse_json_array_strips_code_fences(self):
        parsed = parse_json_array('```json\n[{"id": "1"}]\n```', "test")
        self.assertEqual(parsed, [{"id": "1"}])


class TestBatching(unittest.TestCase):
    def test_batch_of_30_is_sent_in_one_call(self):
        articles = [make_article("خبر", index=index) for index in range(30)]
        cfg = config(batch_size=30)
        responses = [[result_for(article) for article in articles]]
        with mock.patch.object(
            classifier, "classify_with_gemini", side_effect=responses
        ) as gemini:
            classify_articles(articles, cfg)
        self.assertEqual(gemini.call_count, 1)
        self.assertEqual(len(gemini.call_args[0][0]), 30)

    def test_429_splits_batch_to_15(self):
        articles = [make_article("خبر", index=index) for index in range(30)]
        cfg = config(batch_size=30, batch_size_on_429=15)
        with mock.patch.object(
            classifier,
            "classify_with_gemini",
            side_effect=ProviderError("gemini", "http_429"),
        ) as gemini:
            classify_articles(articles, cfg)
        sizes = [len(call.args[0]) for call in gemini.call_args_list]
        self.assertEqual(sizes[0], 30)
        self.assertEqual(sizes[1:], [15, 15])


class TestHttpRetry(unittest.TestCase):
    def test_retry_after_is_respected(self):
        first = mock.Mock(status_code=429, headers={"Retry-After": "1"}, text="")
        second = mock.Mock(status_code=200, headers={}, text="")
        second.json.return_value = {"ok": True}
        cfg = config(max_retries=1)
        with mock.patch.object(
            classifier.requests, "post", side_effect=[first, second]
        ) as post:
            with mock.patch.object(classifier.time, "sleep") as sleep:
                data = http_post_json(
                    "gemini", "https://example.com", {"X-goog-api-key": "secret"}, {}, cfg
                )
        self.assertEqual(data, {"ok": True})
        self.assertEqual(post.call_count, 2)
        sleep.assert_called_once_with(1)

    def test_403_raises_without_retry(self):
        response = mock.Mock(status_code=403, headers={}, text="forbidden")
        cfg = config(max_retries=2)
        with mock.patch.object(classifier.requests, "post", return_value=response) as post:
            with self.assertRaises(ProviderError) as ctx:
                http_post_json("gemini", "https://example.com", {}, {}, cfg)
        self.assertEqual(ctx.exception.kind, "http_403")
        self.assertEqual(post.call_count, 1)

    def test_error_message_does_not_leak_key(self):
        response = mock.Mock(
            status_code=403, headers={}, text="api_key=SUPERSECRET"
        )
        cfg = config(max_retries=0)
        with mock.patch.object(classifier.requests, "post", return_value=response):
            with self.assertRaises(ProviderError) as ctx:
                http_post_json("gemini", "https://example.com", {}, {}, cfg)
        self.assertNotIn("SUPERSECRET", str(ctx.exception.detail))


class TestAlreadyClassified(unittest.TestCase):
    def test_classified_articles_are_not_reclassified(self):
        article = make_article("خبر مصنف")
        article.update(
            {
                "category": "سياسة",
                "summary_ar": "ملخص سابق.",
                "importance_score": 6,
                "classification_provider": "gemini",
                "classification_status": "classified",
            }
        )
        with mock.patch.object(classifier, "classify_with_gemini") as gemini:
            articles, _ = classify_articles([article], config())
        gemini.assert_not_called()
        self.assertEqual(articles[0]["category"], "سياسة")


class TestLocalFallbackHonesty(unittest.TestCase):
    def test_arabic_article_is_labelled_source_arabic(self):
        article = make_article("خبر عربي", content="نص عربي عن الاقتصاد.")
        result = local_classify(article)
        self.assertEqual(result["editorial_style"], "source_arabic")
        self.assertEqual(result["editorial_status"], "done")

    def test_english_article_does_not_claim_translation(self):
        article = make_article("Breaking news", content="English content.")
        article["language"] = "en"
        result = local_classify(article)
        self.assertEqual(result["classification_status"], "fallback")
        self.assertEqual(result["editorial_status"], "pending")
        self.assertNotIn("editorial_style", result)
        self.assertNotIn("editorial_title", result)

    def test_untranslated_english_is_skipped_when_providers_fail(self):
        article = make_article("Breaking news", content="English content.")
        article["language"] = "en"
        with mock.patch.object(classifier, "classify_with_gemini") as gemini:
            articles, stats = classify_articles([article], config(gemini_key=""))
        gemini.assert_not_called()
        self.assertEqual(articles, [])
        self.assertEqual(stats["skipped_untranslated"], 1)


if __name__ == "__main__":
    unittest.main()
