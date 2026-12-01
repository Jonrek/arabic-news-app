"""خادم محلي يقدّم public_data مع CORS لاختبار الواجهة في Chrome.

لا يُستخدم في الإنتاج، ولا يعدّل أي ملف في public_data.
التشغيل:
    python tools/serve_public_data.py 8080
"""

from __future__ import annotations

import functools
import http.server
import pathlib
import sys


class CorsHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self) -> None:
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "If-None-Match, Content-Type")
        self.send_header("Access-Control-Allow-Methods", "GET, HEAD, OPTIONS")
        super().end_headers()

    def do_OPTIONS(self) -> None:  # noqa: N802 - اسم طريقة http.server
        self.send_response(204)
        self.end_headers()


def main() -> None:
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
    root = pathlib.Path(__file__).resolve().parents[2] / "public_data"
    if not root.is_dir():
        raise SystemExit(f"public_data غير موجود: {root}")
    handler = functools.partial(CorsHandler, directory=str(root))
    with http.server.ThreadingHTTPServer(("127.0.0.1", port), handler) as server:
        print(f"Serving {root} at http://localhost:{port}")
        server.serve_forever()


if __name__ == "__main__":
    main()
