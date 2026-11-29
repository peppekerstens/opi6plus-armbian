#!/usr/bin/env bash
set -euo pipefail

# Verify a file against an expected SHA256 hash or .sha256 file.

usage() {
  cat <<'USAGE'
Usage:
  scripts/verify-sha256.sh --file PATH --sha256 HASH
  scripts/verify-sha256.sh --file PATH --sha256-file PATH
USAGE
}

FILE=""
HASH=""
HASH_FILE=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --file) FILE="${2:-}"; shift 2 ;;
    --sha256) HASH="${2:-}"; shift 2 ;;
    --sha256-file) HASH_FILE="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

[[ -n "$FILE" ]] || { usage; exit 2; }
[[ -f "$FILE" ]] || { echo "Missing file: $FILE" >&2; exit 1; }

if [[ -n "$HASH_FILE" ]]; then
  HASH="$(awk '{print $1}' "$HASH_FILE" | head -n1)"
fi
[[ -n "$HASH" ]] || { echo "Provide --sha256 or --sha256-file" >&2; exit 2; }

ACTUAL="$(sha256sum "$FILE" | awk '{print $1}')"
if [[ "$ACTUAL" == "$HASH" ]]; then
  echo "OK $FILE"
  exit 0
fi

echo "MISMATCH $FILE" >&2
echo "expected: $HASH" >&2
echo "actual:   $ACTUAL" >&2
exit 1
