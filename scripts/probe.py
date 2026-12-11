#!/usr/bin/env python3
"""Sample the local lab's database-backed health endpoint."""
import argparse
from datetime import datetime, timezone
import time
import urllib.error
import urllib.request


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--interval", type=float, default=0.25)
    parser.add_argument("--seconds", type=float,
                        help="duration; omit to stop manually with Ctrl-C")
    args = parser.parse_args()
    if args.interval <= 0 or (args.seconds is not None and args.seconds <= 0):
        parser.error("--interval and --seconds must be positive")
    url = f"http://127.0.0.1:{args.port}/health"
    until = None if args.seconds is None else time.monotonic() + args.seconds
    passed = failed = 0
    try:
        while until is None or time.monotonic() < until:
            try:
                with urllib.request.urlopen(url, timeout=5) as response:
                    status = response.status
            except urllib.error.HTTPError as exc:
                status = exc.code
            except (OSError, urllib.error.URLError):
                status = "unreachable"
            passed += status == 200
            failed += status != 200
            when = datetime.now(timezone.utc).isoformat(timespec="milliseconds")
            print(f"{when} {status}", flush=True)
            time.sleep(args.interval)
    except KeyboardInterrupt:
        pass
    print(f"Health samples: {passed} succeeded, {failed} failed", flush=True)
    return 0 if passed and not failed else 1


if __name__ == "__main__":
    raise SystemExit(main())
