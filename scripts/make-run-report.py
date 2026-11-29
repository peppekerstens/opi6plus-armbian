#!/usr/bin/env python3
"""Create a run report from TEMPLATE.md with basic metadata filled in."""

from __future__ import annotations

import argparse
from datetime import datetime, timezone
from pathlib import Path


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kind", required=True, choices=["vendor-llm", "armbian-baseline", "armbian-llm", "soak"])
    ap.add_argument("--out", help="Output file. Default: docs/runs/YYYY-MM-DD-<kind>.md")
    args = ap.parse_args()

    date = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    out = Path(args.out) if args.out else Path(f"docs/runs/{date}-{args.kind}.md")
    template = Path("docs/runs/TEMPLATE.md").read_text(encoding="utf-8")
    text = template.replace("- Date:", f"- Date: {date}", 1)
    text = text.replace("- Image/vendor/Armbian:", f"- Image/vendor/Armbian: {args.kind}", 1)
    out.write_text(text, encoding="utf-8")
    print(out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
