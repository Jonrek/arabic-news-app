"""اختبارات أداة إرسال الإشعارات (بدون شبكة أو مفاتيح حقيقية)."""

from __future__ import annotations

import io
import json
import sys
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from importlib import util as importlib_util
from pathlib import Path
from unittest import mock

BACKEND = Path(__file__).resolve().parents[1]
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

_spec = importlib_util.spec_from_file_location(
    "send_notification", BACKEND / "tools" / "send_notification.py"
)
assert _spec and _spec.loader
sn = importlib_util.module_from_spec(_spec)
sys.modules["send_notification"] = sn
_spec.loader.exec_module(sn)


def latest_document(articles: list[dict]) -> dict:
    return {"generated_at": "2026-12-01T10:00:00Z", "articles": articles}


class BuildMessageTests(unittest.TestCase):
    def test_requires_title(self) -> None:
        with self.assertRaises(sn.NotificationError):
            sn.build_message(title="   ", body="x", topic="news_all")

    def test_breaking_uses_high_priority(self) -> None:
        message = sn.build_message(
            title="عاجل",
            body="نص",
            topic="news_breaking",
            kind="breaking",
            article_id="a1",
        )["message"]
        self.assertEqual(message["topic"], "news_breaking")
        self.assertEqual(message["android"]["priority"], "high")
        self.assertEqual(message["android"]["notification"]["channel_id"], "news_breaking")
        self.assertEqual(message["data"]["kind"], "breaking")
        self.assertEqual(message["data"]["article_id"], "a1")

    def test_topic_is_validated(self) -> None:
        with self.assertRaises(sn.NotificationError):
            sn.normalize_topic("bad topic!")
        self.assertEqual(sn.normalize_topic(""), "news_all")

    def test_link_credentials_are_redacted(self) -> None:
        message = sn.build_message(
            title="عنوان",
            body="",
            topic="news_all",
            link="https://user:secret@example.com/a",
        )["message"]
        self.assertNotIn("secret", message["data"]["link"])
        self.assertIn("example.com/a", message["data"]["link"])


class BreakingSelectionTests(unittest.TestCase):
    def test_picks_highest_above_threshold_then_skips_notified(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            latest = root / "latest.json"
            state = root / "state.json"
            latest.write_text(
                json.dumps(
                    latest_document(
                        [
                            {"id": "low", "title": "منخفض", "importance_score": 5},
                            {"id": "high", "title": "عاجل", "importance_score": 10,
                             "editorial_title": "عنوان تحريري", "category": "سياسة",
                             "url": "https://example.com/high"},
                            {"id": "mid", "title": "متوسط", "importance_score": 9},
                        ]
                    ),
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            picked = sn.find_breaking(latest, 9, state)
            self.assertIsNotNone(picked)
            assert picked is not None
            self.assertEqual(picked["article_id"], "high")
            self.assertEqual(picked["title"], "عنوان تحريري")

            sn.remember_breaking(state, "high")
            next_pick = sn.find_breaking(latest, 9, state)
            assert next_pick is not None
            self.assertEqual(next_pick["article_id"], "mid")

    def test_force_repeats_even_when_notified(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            latest = root / "latest.json"
            state = root / "state.json"
            latest.write_text(
                json.dumps(
                    latest_document(
                        [{"id": "a1", "title": "عاجل", "importance_score": 10}]
                    ),
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            sn.remember_breaking(state, "a1")
            self.assertIsNone(sn.find_breaking(latest, 9, state))
            forced = sn.find_breaking(latest, 9, state, force=True)
            assert forced is not None
            self.assertEqual(forced["article_id"], "a1")

    def test_invalid_latest_file_raises(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            latest = root / "latest.json"
            latest.write_text("not json", encoding="utf-8")
            with self.assertRaises(sn.NotificationError):
                sn.find_breaking(latest, 9, root / "state.json")


class MainTests(unittest.TestCase):
    def test_dry_run_does_not_require_credentials(self) -> None:
        buffer = io.StringIO()
        with redirect_stdout(buffer):
            code = sn.main(["--title", "عنوان", "--body", "نص", "--dry-run"])
        self.assertEqual(code, 0)
        payload = json.loads(buffer.getvalue())
        self.assertTrue(payload["dry_run"])
        self.assertEqual(payload["message"]["message"]["notification"]["title"], "عنوان")

    def test_real_send_without_credentials_refuses(self) -> None:
        with mock.patch.dict("os.environ", {}, clear=True):
            buffer = io.StringIO()
            with redirect_stderr(buffer):
                code = sn.main(["--title", "عنوان", "--body", "نص"])
        self.assertEqual(code, 2)
        self.assertIn("credentials", buffer.getvalue())

    def test_invalid_service_account_json_is_rejected(self) -> None:
        with mock.patch.dict(
            "os.environ", {"FCM_SERVICE_ACCOUNT_JSON": "{not json"}, clear=True
        ):
            with self.assertRaises(sn.NotificationError):
                sn.load_service_account()


if __name__ == "__main__":
    unittest.main()
