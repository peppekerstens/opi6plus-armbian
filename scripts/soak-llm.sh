#!/usr/bin/env bash
set -euo pipefail

# Simple soak test: repeatedly call the prompt runner for N minutes.

usage() {
  cat <<'USAGE'
Usage: scripts/soak-llm.sh --server URL --model MODEL [--minutes 30] [--prompts bench/prompts.jsonl] [--out DIR]
USAGE
}

SERVER=""
MODEL=""
MINUTES=30
PROMPTS="bench/prompts.jsonl"
OUT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --server) SERVER="${2:-}"; shift 2 ;;
    --model) MODEL="${2:-}"; shift 2 ;;
    --minutes) MINUTES="${2:-}"; shift 2 ;;
    --prompts) PROMPTS="${2:-}"; shift 2 ;;
    --out) OUT="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

[[ -n "$SERVER" && -n "$MODEL" ]] || { usage; exit 2; }
TS="$(date -u +%Y%m%d-%H%M%SZ)"
OUT="${OUT:-results/soak-$TS}"
mkdir -p "$OUT"
END=$(( $(date +%s) + MINUTES*60 ))
i=0
while [[ "$(date +%s)" -lt "$END" ]]; do
  i=$((i+1))
  python3 scripts/run-prompts.py --server "$SERVER" --model "$MODEL" --prompts "$PROMPTS" --out "$OUT/pass-$i.jsonl"
  scripts/collect-baseline.sh --out "$OUT/sample-$i" >/dev/null || true
  sleep 5
done
echo "DONE $OUT"
