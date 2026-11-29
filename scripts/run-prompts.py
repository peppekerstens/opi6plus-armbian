#!/usr/bin/env python3
"""Run prompt set against an OpenAI-compatible server and record timing."""

from __future__ import annotations

import argparse
import json
import time
import urllib.request
from pathlib import Path


def post_json(url: str, payload: dict) -> dict:
    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=300) as resp:
        return json.loads(resp.read().decode("utf-8"))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--server", required=True, help="Base URL, e.g. http://127.0.0.1:8080/v1")
    ap.add_argument("--model", required=True)
    ap.add_argument("--prompts", required=True)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()

    prompts = [json.loads(line) for line in Path(args.prompts).read_text().splitlines() if line.strip()]
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)

    url = args.server.rstrip("/") + "/chat/completions"
    with out.open("w", encoding="utf-8") as f:
        for item in prompts:
            payload = {
                "model": args.model,
                "messages": [{"role": "user", "content": item["prompt"]}],
                "temperature": 0,
                "max_tokens": item.get("max_tokens", 128),
            }
            t0 = time.time()
            try:
                resp = post_json(url, payload)
                dt = time.time() - t0
                content = (((resp.get("choices") or [{}])[0].get("message") or {}).get("content"))
                row = {
                    "id": item.get("id"),
                    "ok": True,
                    "seconds": round(dt, 3),
                    "response": content,
                    "usage": resp.get("usage"),
                }
            except Exception as exc:  # noqa: BLE001
                dt = time.time() - t0
                row = {"id": item.get("id"), "ok": False, "seconds": round(dt, 3), "error": str(exc)}
            f.write(json.dumps(row, ensure_ascii=False) + "\n")
            print(json.dumps({"id": row["id"], "ok": row["ok"], "seconds": row["seconds"]}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
