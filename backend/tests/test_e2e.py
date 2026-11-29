"""اختبار تكامل شامل بلا مفاتيح API: Fixtures → Collector → Local → JSON → Validation."""

from __future__ import annotations

import contextlib
import io
import json
import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

BACKEND = Path(__file__).resolve().parents[1]
if str(BACKEND) not in sys.path:
    sys.path.insert(0, str(BACKEND))

import classifier  # noqa: E402
import collector  # noqa: E402
from validator import validate_all  # noqa: E402

FIXTURES = Path(__file__).parent / "fixtures"


def rss_bytes() -> bytes:
    return (FIXTURES / "sample_rss.xml").read_bytes()


def telegram_bytes() -> bytes:
    return (FIXTURES / "telegram_sample.html").read_bytes()


def fake_http_get(url, config, session=None):
    if "t.me" in url:
        return telegram_bytes()
    if "rss" in url or "feed" in url:
        return rss_bytes()
    raise AssertionError(f"unexpected URL in test: {url}")


def write_sources(root: Path) -> Path:
    path = root / "sources.json"
    path.write_text(
        json.dumps(
            {
                "schema_version": 1,
                "retention": {
                    "latest_limit": 200,
                    "social_limit": 200,
                    "retention_days": 60,
                },
                "sources": [
                    {
                        "id": "fixture_rss",
                        "name": "مصدر اختباري",
                        "type": "direct_rss",
                        "url": "https://example.com/rss",
                        "enabled": True,
                    },
                    {
                        "id": "fixture_tg",
                        "name": "قناة اختبارية",
                        "type": "telegram_public",
                        "channel": "testchannel",
                        "enabled": True,
                    },
                ],
            },
            ensure_ascii=False,
        ),
        encoding="utf-8",
    )
    return path


class TestEndToEnd(unittest.TestCase):
    def test_full_pipeline_without_ai_keys(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            sources_path = write_sources(root)
            public_dir = root / "public_data"
            work_dir = root / "work"
            env = {
                "PUBLIC_DATA_BASE_URL": "",
                "PUBLIC_DATA_DIR": str(public_dir),
                "WORK_DIR": str(work_dir),
                "GEMINI_API_KEY": "",
                "GROQ_API_KEY": "",
                "OPENROUTER_API_KEY": "",
            }
            with mock.patch.dict(os.environ, env, clear=False):
                with mock.patch.object(
                    collector, "http_get", side_effect=fake_http_get
                ):
                    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(
                        io.StringIO()
                    ):
                        collect_code = collector.main(
                            [
                                "--sources",
                                str(sources_path),
                                "--out-dir",
                                str(public_dir),
                                "--work-dir",
                                str(work_dir),
                            ]
                        )
                        classify_code = classifier.main(
                            [
                                "--state",
                                str(work_dir / "collected.json"),
                                "--out-dir",
                                str(public_dir),
                                "--work-dir",
                                str(work_dir),
                                "--sources",
                                str(sources_path),
                            ]
                        )
            self.assertEqual(collect_code, 0)
            self.assertEqual(classify_code, 0)

            report = validate_all(public_dir)
            self.assertEqual({name: errs for name, errs in report.items() if errs}, {})

            latest = json.loads(
                (public_dir / "latest.json").read_text(encoding="utf-8")
            )
            social = json.loads(
                (public_dir / "social.json").read_text(encoding="utf-8")
            )
            meta = json.loads((public_dir / "meta.json").read_text(encoding="utf-8"))

            self.assertEqual(len(latest["articles"]), 3)
            self.assertEqual(len(social["social"]), 3)
            self.assertEqual(meta["total_articles"], 3)
            self.assertEqual(meta["social_posts"], 3)
            for article in latest["articles"]:
                self.assertEqual(
                    article["classification_provider"], "local_fallback"
                )
                self.assertEqual(article["classification_status"], "fallback")
                self.assertTrue(article["summary_ar"])
                self.assertIn(article["category"], {
                    "سياسة",
                    "اقتصاد",
                    "تقنية",
                    "محليات",
                    "رياضة",
                    "صحة",
                    "منوعات",
                })
            self.assertEqual(meta["ai_provider_usage"]["local_fallback"], 3)

    def test_second_run_preserves_classification(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            sources_path = write_sources(root)
            public_dir = root / "public_data"
            work_dir = root / "work"
            env = {
                "PUBLIC_DATA_BASE_URL": "",
                "PUBLIC_DATA_DIR": str(public_dir),
                "WORK_DIR": str(work_dir),
                "GEMINI_API_KEY": "",
                "GROQ_API_KEY": "",
                "OPENROUTER_API_KEY": "",
            }
            commands = [
                [
                    "--sources",
                    str(sources_path),
                    "--out-dir",
                    str(public_dir),
                    "--work-dir",
                    str(work_dir),
                ]
            ]
            with mock.patch.dict(os.environ, env, clear=False):
                with mock.patch.object(
                    collector, "http_get", side_effect=fake_http_get
                ):
                    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(
                        io.StringIO()
                    ):
                        collector.main(commands[0])
                        classifier.main(
                            [
                                "--state",
                                str(work_dir / "collected.json"),
                                "--out-dir",
                                str(public_dir),
                                "--work-dir",
                                str(work_dir),
                                "--sources",
                                str(sources_path),
                            ]
                        )
                        first = json.loads(
                            (public_dir / "latest.json").read_text(encoding="utf-8")
                        )
                        collector.main(commands[0])
                        classifier.main(
                            [
                                "--state",
                                str(work_dir / "collected.json"),
                                "--out-dir",
                                str(public_dir),
                                "--work-dir",
                                str(work_dir),
                                "--sources",
                                str(sources_path),
                            ]
                        )
                        second = json.loads(
                            (public_dir / "latest.json").read_text(encoding="utf-8")
                        )
                        meta = json.loads(
                            (public_dir / "meta.json").read_text(encoding="utf-8")
                        )
            self.assertEqual(len(first["articles"]), len(second["articles"]))
            self.assertEqual(meta["new_articles"], 0)
            first_by_id = {item["id"]: item for item in first["articles"]}
            for item in second["articles"]:
                self.assertEqual(
                    item["summary_ar"], first_by_id[item["id"]]["summary_ar"]
                )
                self.assertEqual(
                    item["classification_provider"],
                    first_by_id[item["id"]]["classification_provider"],
                )

    def test_collector_aborts_when_previous_json_is_corrupt(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            sources_path = write_sources(root)
            public_dir = root / "public_data"
            public_dir.mkdir()
            (public_dir / "latest.json").write_text("{broken", encoding="utf-8")
            (public_dir / "social.json").write_text(
                '{"schema_version":1,"generated_at":"2026-11-29T08:00:00Z","social":[]}',
                encoding="utf-8",
            )
            env = {
                "PUBLIC_DATA_BASE_URL": "",
                "PUBLIC_DATA_DIR": str(public_dir),
                "WORK_DIR": str(root / "work"),
            }
            with mock.patch.dict(os.environ, env, clear=False):
                with mock.patch.object(
                    collector, "http_get", side_effect=fake_http_get
                ):
                    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(
                        io.StringIO()
                    ):
                        code = collector.main(
                            [
                                "--sources",
                                str(sources_path),
                                "--out-dir",
                                str(public_dir),
                                "--work-dir",
                                str(root / "work"),
                            ]
                        )
            self.assertEqual(code, 2)
            # لم تُلمس النسخة السابقة
            self.assertEqual(
                (public_dir / "latest.json").read_text(encoding="utf-8"), "{broken"
            )


if __name__ == "__main__":
    unittest.main()
