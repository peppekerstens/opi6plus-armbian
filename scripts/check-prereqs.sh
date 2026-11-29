#!/usr/bin/env bash
set -euo pipefail

# Check host prerequisites for benchmark scripts. Safe: read-only.

missing=0
check() {
  local cmd="$1"
  if command -v "$cmd" >/dev/null 2>&1; then
    printf 'ok\t%s\t%s\n' "$cmd" "$(command -v "$cmd")"
  else
    printf 'miss\t%s\n' "$cmd"
    missing=1
  fi
}

check bash
check python3
check git
check cmake
check curl
check sha256sum
check lscpu
check lsblk
check lspci
check vulkaninfo || true

if [[ "$missing" -ne 0 ]]; then
  echo "missing required commands" >&2
  exit 1
fi
