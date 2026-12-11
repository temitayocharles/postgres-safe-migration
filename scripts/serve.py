#!/usr/bin/env python3
"""Loopback-only health endpoint backed by the original orders schema."""
import argparse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import subprocess

LAB = Path(__file__).resolve().parent / "lab.sh"


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/health":
            self.send_error(404)
            return
        try:
            result = subprocess.run(
                [str(LAB), "sql", "--tuples-only", "--no-align", "--command",
                 "SET statement_timeout = '2s'; SELECT status FROM orders WHERE id = 1;"],
                capture_output=True, text=True, check=False, timeout=4,
            )
            ok = result.returncode == 0 and result.stdout.splitlines()[-1:] == ["queued"]
        except (OSError, subprocess.TimeoutExpired):
            ok = False
        body = b'{"status":"ok"}\n' if ok else b'{"status":"unavailable"}\n'
        self.send_response(200 if ok else 503)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--announce-port", type=Path,
                        help="write the bound port to this file (use with --port 0)")
    args = parser.parse_args()
    with ThreadingHTTPServer(("127.0.0.1", args.port), Handler) as server:
        port = server.server_address[1]
        if args.announce_port:
            args.announce_port.write_text(f"{port}\n", encoding="ascii")
        print(f"Health endpoint: http://127.0.0.1:{port}/health", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
