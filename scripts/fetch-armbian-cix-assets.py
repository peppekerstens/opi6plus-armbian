#!/usr/bin/env python3
"""Fetch CIX ACPI assets from armbian/os releases and write evidence files."""

from __future__ import annotations

import json
import re
import urllib.request
from pathlib import Path

API = "https://api.github.com/repos/armbian/os/releases?per_page=20"
OUT_TXT = Path("docs/research/evidence/2026-11-29-armbian-os-cix-assets.txt")
OUT_MD = Path("docs/research/evidence/2026-11-29-armbian-os-cix-assets.md")


def main() -> int:
    req = urllib.request.Request(API, headers={"User-Agent": "opi6plus-armbian-research"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        releases = json.loads(resp.read().decode("utf-8"))

    rows = []
    for rel in releases:
        tag = rel.get("tag_name", "")
        for asset in rel.get("assets", []):
            name = asset.get("name", "")
            if "cix-acpi" not in name.lower() and "orangepi6" not in name.lower():
                continue
            rows.append(
                {
                    "tag": tag,
                    "name": name,
                    "size": asset.get("size"),
                    "url": asset.get("browser_download_url"),
                    "created_at": asset.get("created_at"),
                }
            )

    OUT_TXT.parent.mkdir(parents=True, exist_ok=True)
    with OUT_TXT.open("w", encoding="utf-8") as f:
        for r in rows:
            f.write(f"{r['tag']}\t{r['size']}\t{r['name']}\t{r['url']}\n")

    with OUT_MD.open("w", encoding="utf-8") as f:
        f.write("# Armbian OS CIX ACPI assets\n\n")
        f.write(f"Source: {API}\n\n")
        f.write("| Release | Size | Asset | URL |\n|---|---:|---|---|\n")
        for r in rows:
            f.write(f"| {r['tag']} | {r['size']} | `{r['name']}` | {r['url']} |\n")
        if not rows:
            f.write("| none | 0 | none | none |\n")

    print(f"rows={len(rows)}")
    print(OUT_TXT)
    print(OUT_MD)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
