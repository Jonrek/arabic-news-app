"""اختبارات أداة إعادة تحرير الأرشيف (بدون شبكة أو مفاتيح حقيقية)."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from importlib import util as importlib_util
from pathlib import Path

BACKEND = Path(__file__).resolve().parents[1]
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

# نحمّل الأداة بمسار صريح دون إضافة مجلد tools إلى sys.path
# حتى لا يتعارض tools/test_sources.py مع tests/test_sources.py.
_spec = importlib_util.spec_from_file_location(
    "reedit_archive", BACKEND / "tools" / "reedit_archive.py"
)
assert _spec and _spec.loader
ra = importlib_util.module_from_spec(_spec)
sys.modules["reedit_archive"] = ra
_spec.loader.exec_module(ra)

from classifier import ClassifierConfig  # noqa: E402


def article(item_id: str = "a1", provider: str = "local_fallback") -> dict:
    return {
        "id": item_id,
        "title": "عنوان أصلي",
        "summary_ar": "ملخص أصلي",
        "content": "نص الخبر الأصلي",
        "url": "https://example.com/a1",
        "source_id": "src",
        "source_name": "المصدر",
        "source_type": "direct_rss",
        "category": "سياسة",
        "importance_score": 5,
        "published_at": "2026-01-01T00:00:00Z",
        "fetched_at": "2026-01-01T00:00:00Z",
        "image_url": None,
        "classification_provider": provider,
        "classification_status": "fallback" if provider == "local_fallback" else "classified",
        "editorial_title": "عنوان تحريري قديم",
        "editorial_summary": "ملخص تحريري قديم",
        "editorial_style": "professional_arabic",
        "title_original": "عنوان أصلي",
        "summary_original": "ملخص أصلي",
        "language": "ar",
    }


def fake_classify(working, config, force=False):
    output = []
    for item in working:
        edited = dict(item)
        edited.update(
            {
                "category": "اقتصاد",
                "importance_score": 7,
                "summary_ar": "ملخص تحريري جديد.",
                "editorial_title": "عنوان تحريري جديد",
                "editorial_summary": "ملخص تحريري جديد.",
                "editorial_style": "professional_arabic",
                "classification_provider": "gemini",
                "classification_status": "classified",
            }
        )
        output.append(edited)
    return output, {"providers": {"gemini": len(output)}}


def fake_failing(working, config, force=False):
    output = []
    for item in working:
        out = dict(item)
        out.update(
            {
                "classification_provider": "local_fallback",
                "classification_status": "fallback",
            }
        )
        output.append(out)
    return output, {}


class ReeditArchiveTests(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.base = Path(self.tmp.name)
        self.latest = self.base / "latest.json"
        self.ledger = self.base / "ledger.json"
        self.document = {
            "schema_version": 1,
            "generated_at": "2026-01-01T00:00:00Z",
            "articles": [article("a1"), article("a2", provider="gemini")],
        }
        self.latest.write_text(
            json.dumps(self.document, ensure_ascii=False), encoding="utf-8"
        )

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def test_select_candidates_skips_done_and_respects_limit(self) -> None:
        ledger = {"a1": {"status": "done", "attempts": 1}}
        selected = ra.select_candidates(
            self.document["articles"], ledger, limit=5, max_attempts=2
        )
        self.assertEqual([a["id"] for a in selected], ["a2"])
        limited = ra.select_candidates(
            self.document["articles"], {}, limit=1, max_attempts=2
        )
        self.assertEqual(len(limited), 1)

    def test_max_attempts_blocks_candidate(self) -> None:
        ledger = {"a1": {"status": "failed", "attempts": 2}}
        self.assertEqual(
            ra.select_candidates([self.document["articles"][0]], ledger, 5, 2), []
        )

    def test_dry_run_does_not_write(self) -> None:
        result = ra.run(
            latest_path=self.latest,
            ledger_path=self.ledger,
            backup_dir=self.base,
            limit=1,
            max_attempts=2,
            dry_run=True,
            force=False,
        )
        self.assertEqual(result["updated"], 0)
        self.assertFalse(self.ledger.exists())
        self.assertEqual(
            json.loads(self.latest.read_text(encoding="utf-8")), self.document
        )

    def test_apply_preserves_originals_and_writes_backup(self) -> None:
        config = ClassifierConfig(gemini_key="dummy")
        result = ra.run(
            latest_path=self.latest,
            ledger_path=self.ledger,
            backup_dir=self.base,
            limit=1,
            max_attempts=2,
            dry_run=False,
            force=False,
            classify_fn=fake_classify,
            config=config,
        )
        self.assertEqual(result["updated"], 1)
        written = json.loads(self.latest.read_text(encoding="utf-8"))
        updated = written["articles"][0]
        self.assertEqual(updated["title"], "عنوان تحريري جديد")
        self.assertEqual(updated["summary_ar"], "ملخص تحريري جديد.")
        self.assertEqual(updated["title_original"], "عنوان أصلي")
        self.assertEqual(updated["summary_original"], "ملخص أصلي")
        self.assertEqual(updated["category"], "اقتصاد")
        self.assertEqual(updated["editorial_status"], "done")
        self.assertEqual(updated["classification_provider"], "gemini")
        # الرابط والمصدر والتاريخ لا تتغيّر.
        self.assertEqual(updated["url"], "https://example.com/a1")
        self.assertEqual(updated["published_at"], "2026-01-01T00:00:00Z")
        backups = list(self.base.glob("reedit_backup_*.json"))
        self.assertEqual(len(backups), 1)
        ledger = json.loads(self.ledger.read_text(encoding="utf-8"))
        self.assertEqual(ledger["a1"]["status"], "done")

    def test_failed_provider_is_recorded_without_overwriting(self) -> None:
        config = ClassifierConfig(gemini_key="dummy")
        result = ra.run(
            latest_path=self.latest,
            ledger_path=self.ledger,
            backup_dir=self.base,
            limit=1,
            max_attempts=2,
            dry_run=False,
            force=False,
            classify_fn=fake_failing,
            config=config,
        )
        self.assertEqual(result["failed"], 1)
        self.assertEqual(result["updated"], 0)
        ledger = json.loads(self.ledger.read_text(encoding="utf-8"))
        self.assertEqual(ledger["a1"]["status"], "failed")
        written = json.loads(self.latest.read_text(encoding="utf-8"))
        self.assertEqual(written["articles"][0]["title"], "عنوان أصلي")

    def test_rollback_restores_backup(self) -> None:
        backup = self.base / "backup.json"
        backup.write_text(
            json.dumps(self.document, ensure_ascii=False), encoding="utf-8"
        )
        self.latest.write_text(
            json.dumps({"schema_version": 1, "articles": []}), encoding="utf-8"
        )
        ra.rollback(backup, self.latest)
        restored = json.loads(self.latest.read_text(encoding="utf-8"))
        self.assertEqual(len(restored["articles"]), 2)

    def test_no_ai_key_raises_for_apply(self) -> None:
        with self.assertRaises(RuntimeError):
            ra.run(
                latest_path=self.latest,
                ledger_path=self.ledger,
                backup_dir=self.base,
                limit=1,
                max_attempts=2,
                dry_run=False,
                force=False,
                config=ClassifierConfig(),
            )


if __name__ == "__main__":
    unittest.main()
