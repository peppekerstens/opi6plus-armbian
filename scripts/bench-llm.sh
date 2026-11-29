#!/usr/bin/env bash
set -euo pipefail

# Run a simple llama.cpp benchmark and prompt timing.
# Requires a running llama-server or a local model path for llama-bench.

usage() {
  cat <<'USAGE'
Usage: scripts/bench-llm.sh --llama-dir DIR --model PATH [--server URL] [--out DIR]

Options:
  --llama-dir DIR  llama.cpp directory (default: $HOME/src/llama.cpp)
  --model PATH     GGUF model path
  --server URL     OpenAI-compatible server URL for prompt tests (optional)
  --out DIR        Output directory (default: results/bench-YYYYmmdd-HHMMSS)
USAGE
}

LLAMA_DIR="$HOME/src/llama.cpp"
MODEL=""
SERVER=""
OUT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --llama-dir) LLAMA_DIR="${2:-}"; shift 2 ;;
    --model) MODEL="${2:-}"; shift 2 ;;
    --server) SERVER="${2:-}"; shift 2 ;;
    --out) OUT="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

[[ -n "$MODEL" ]] || { echo "--model is required" >&2; usage; exit 2; }
TS="$(date -u +%Y%m%d-%H%M%SZ)"
OUT="${OUT:-results/bench-$TS}"
mkdir -p "$OUT"

BENCH="$LLAMA_DIR/build/bin/llama-bench"
if [[ -x "$BENCH" ]]; then
  echo "== llama-bench ==" | tee "$OUT/llama-bench.log"
  "$BENCH" -m "$MODEL" -p 512 -n 128 -t "$(nproc)" | tee "$OUT/llama-bench.txt"
else
  echo "llama-bench not found at $BENCH" | tee "$OUT/llama-bench.txt"
fi

if [[ -n "$SERVER" ]]; then
  echo "== prompt timing ==" | tee "$OUT/prompts.log"
  python3 scripts/run-prompts.py --server "$SERVER" --model "$(basename "$MODEL")" \
    --prompts bench/prompts.jsonl --out "$OUT/prompts.jsonl"
fi

echo "DONE $OUT"
