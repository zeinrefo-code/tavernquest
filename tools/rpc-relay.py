#!/usr/bin/env python3
"""Local JSON-RPC relay: gnokey (no proxy support) -> this relay over plain
HTTP on localhost -> curl (proxy-aware) -> https://rpc.onyx.testnets.gno.land
Forwards POST bodies and GET query strings verbatim."""
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit

UPSTREAM = "https://rpc.onyx.testnets.gno.land:443"


class Relay(BaseHTTPRequestHandler):
    def _forward(self, body=None):
        url = UPSTREAM + self.path
        cmd = ["curl", "-s", "-m", "60", url]
        if body is not None:
            cmd += ["-X", "POST", "-H", "Content-Type: application/json",
                    "--data-binary", "@-"]
        p = subprocess.run(cmd, input=body, capture_output=True)
        out = p.stdout
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(out)))
        self.end_headers()
        self.wfile.write(out)

    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        self._forward(self.rfile.read(n) if n else b"")

    def do_GET(self):
        self._forward(None)

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", 26657), Relay).serve_forever()
