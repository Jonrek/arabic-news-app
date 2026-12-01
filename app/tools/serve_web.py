from __future__ import annotations
import functools, http.server, pathlib, sys
class Handler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Access-Control-Allow-Origin','*')
        self.send_header('Cache-Control','no-store')
        super().end_headers()
    def do_OPTIONS(self):
        self.send_response(204); self.end_headers()
def main():
    port=int(sys.argv[1]) if len(sys.argv)>1 else 8081
    root=pathlib.Path(sys.argv[2]).resolve() if len(sys.argv)>2 else pathlib.Path(__file__).resolve().parents[1]/'build'/'web'
    with http.server.ThreadingHTTPServer(('127.0.0.1',port), functools.partial(Handler,directory=str(root))) as s:
        print(f'Serving {root} at http://127.0.0.1:{port}')
        s.serve_forever()
if __name__=='__main__': main()
