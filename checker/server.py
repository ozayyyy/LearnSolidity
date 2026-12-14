#!/usr/bin/env python3
"""Integrated local app server: frontend + checker API. Stdlib only.

    python3 checker/server.py [--port 8765]
    -> open http://127.0.0.1:8765

Binds 127.0.0.1 only. No auth — this is a local development API, do not
expose it publicly as-is (it compiles and runs submitted Solidity in a
temp Foundry project via forge test).

Endpoints:
    GET  /                  -> frontend/index.html (the course app)
    GET  /app.js, /styles.css, /projects.js, /tailwind.js -> static assets
    GET  /health            -> {"ok": true, "chapters": N}
    GET  /manifest          -> manifest.json contents
    GET  /chapters/<id>     -> chapter metadata + starting code (no answer)
    GET  /chapters/<id>/answer -> reference solution, fetched only on reveal
    POST /check             -> {"chapter_id": "L01C01", "code": "..."}
                               returns behavioural test result JSON
"""
import argparse
import json
import mimetypes
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check as checker  # noqa: E402

ROOT = checker.ROOT
FRONTEND = ROOT / "frontend"
STATIC_FILES = {"index.html", "app.js", "styles.css", "projects.js", "tailwind.js"}


class Handler(BaseHTTPRequestHandler):
    def _send(self, status, payload):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.end_headers()
        self.wfile.write(body)

    def _send_file(self, path):
        body = path.read_bytes()
        ctype = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
        if ctype.startswith("text/") or ctype in ("application/javascript", "application/json"):
            ctype += "; charset=utf-8"
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self._send(204, {})

    def do_GET(self):
        path = self.path.split("?", 1)[0]
        if path in ("/", "/index.html"):
            index = FRONTEND / "index.html"
            if index.exists():
                self._send_file(index)
            else:
                self._send(404, {"ok": False, "error": "frontend/index.html missing"})
        elif path.lstrip("/") in STATIC_FILES:
            asset = (FRONTEND / path.lstrip("/")).resolve()
            if asset.parent == FRONTEND.resolve() and asset.exists():
                self._send_file(asset)
            else:
                self._send(404, {"ok": False, "error": "not found"})
        elif path == "/health":
            self._send(200, {"ok": True, "chapters": len(checker.discover_chapters()),
                             "forge": checker.find_forge()})
        elif path in ("/manifest", "/manifest.json"):
            manifest = ROOT / "manifest.json"
            if manifest.exists():
                self._send(200, json.loads(manifest.read_text(encoding="utf-8")))
            else:
                self._send(404, {"ok": False, "error": "manifest.json not generated yet; "
                                 "run python3 tools/build_manifest.py"})
        elif path.startswith("/chapters/"):
            parts = path.strip("/").split("/")
            cid = parts[1] if len(parts) > 1 else ""
            ch = checker.get_chapter(cid)
            if not ch:
                self._send(404, {"ok": False, "error": "unknown chapter"})
                return
            if len(parts) == 3 and parts[2] == "answer":
                answer = ROOT / ch["answer_code_path"]
                if not answer.exists():
                    self._send(404, {"ok": False, "error": "answer not found"})
                    return
                self._send(200, {
                    "chapter_id": ch["id"],
                    "contract_name": ch["contract_name"],
                    "code": answer.read_text(encoding="utf-8"),
                })
                return
            if len(parts) != 2:
                self._send(404, {"ok": False, "error": "not found"})
                return
            view = {k: v for k, v in ch.items() if k != "answer_code_path"}
            starter = ROOT / ch["starting_code_path"]
            view["starting_code"] = starter.read_text(encoding="utf-8") if starter.exists() else ""
            self._send(200, view)
        else:
            self._send(404, {"ok": False, "error": "not found"})

    def do_POST(self):
        if self.path != "/check":
            self._send(404, {"ok": False, "error": "not found"})
            return
        try:
            length = int(self.headers.get("Content-Length", 0))
            payload = json.loads(self.rfile.read(length) or b"{}")
        except (ValueError, json.JSONDecodeError):
            self._send(400, {"ok": False, "error": "invalid JSON body"})
            return
        chapter_id = payload.get("chapter_id", "")
        code = payload.get("code", "")
        if not chapter_id or not code:
            self._send(400, {"ok": False, "error": "chapter_id and code are required"})
            return
        result = checker.check_code(chapter_id, code)
        self._send(200 if "error" not in result else 400, result)

    def log_message(self, fmt, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8765)
    args = parser.parse_args()
    server = ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
    print(f"Solidity From Real Projects on http://127.0.0.1:{args.port} (localhost only, dev use)")
    server.serve_forever()


if __name__ == "__main__":
    main()
