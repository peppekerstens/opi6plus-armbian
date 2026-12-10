#!/usr/bin/env python3
"""Run short sanity prompts against an OpenAI-compatible llama-server.

Usage: sanity-prompts.py [SERVER_URL] [OUT_JSONL]
Saves one JSON line per prompt: id, prompt, response, latency, tok/s.
Focus: reasonable answers + rough tok/s. Not a model-quality test.
"""
import json, sys, time, urllib.request

SERVER = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8080"
OUT = sys.argv[2] if len(sys.argv) > 2 else "sanity-prompts.jsonl"

PROMPTS = [
    ("math", "What is 17 * 23? Answer with the number only.", 32),
    ("capital", "What is the capital of France? Answer with the name only.", 16),
    ("ssd", "Explain what an SSD is in one short sentence.", 64),
    ("code", "Write a Python function add(a, b) that returns the sum. Code only.", 96),
    ("planets", "Name three planets in the solar system. One line.", 48),
]


def post(prompt, max_tokens):
    body = json.dumps({
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": max_tokens,
        "temperature": 0.0,
        "stream": False,
    }).encode()
    req = urllib.request.Request(
        SERVER + "/v1/chat/completions", data=body,
        headers={"Content-Type": "application/json"})
    t0 = time.monotonic()
    with urllib.request.urlopen(req, timeout=300) as r:
        data = json.loads(r.read())
    dt = time.monotonic() - t0
    return data, dt


rows = []
with open(OUT, "w") as f:
    for pid, prompt, mt in PROMPTS:
        try:
            data, dt = post(prompt, mt)
            text = data["choices"][0]["message"]["content"].strip()
            usage = data.get("usage", {})
            row = {
                "id": pid, "prompt": prompt, "max_tokens": mt,
                "latency_s": round(dt, 3),
                "prompt_tokens": usage.get("prompt_tokens"),
                "completion_tokens": usage.get("completion_tokens"),
                "tok_per_s": round((usage.get("completion_tokens") or 0) / dt, 2),
                "response": text, "error": None,
            }
        except Exception as e:  # record and continue
            row = {"id": pid, "prompt": prompt, "max_tokens": mt,
                   "response": None, "error": str(e)}
        f.write(json.dumps(row) + "\n")
        rows.append(row)

ok = sum(1 for r in rows if not r.get("error"))
print(f"SUMMARY ok={ok}/{len(rows)}")
