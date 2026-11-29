#!/usr/bin/env bash
set -euo pipefail

# Check GPU and Vulkan availability. Safe: read-only probes.

OUT="${1:-results/gpu-vulkan-$(date -u +%Y%m%d-%H%M%SZ)}"
mkdir -p "$OUT"

run() {
  local name="$1"; shift
  echo "== $name ==" | tee "$OUT/$name.log"
  ( "$@" ) >"$OUT/$name.txt" 2>&1 || echo "exit=$?" >>"$OUT/$name.txt"
}

run uname uname -a
run drm-ls ls -l /dev/dri || true
run modules bash -lc 'lsmod | grep -E "panthor|mali|kbase|amdgpu|drm" || true'
run lspci-gpu bash -lc "lspci -nnk | grep -EA3 'VGA|3D|Display' || true"
run glxinfo bash -lc 'command -v glxinfo >/dev/null && glxinfo -B || echo "glxinfo not installed"'
run vulkaninfo bash -lc 'command -v vulkaninfo >/dev/null && vulkaninfo --summary || echo "vulkaninfo not installed"'
run icd bash -lc 'ls -l /usr/share/vulkan/icd.d /etc/vulkan/icd.d 2>/dev/null || true'
run clinfo bash -lc 'command -v clinfo >/dev/null && clinfo || echo "clinfo not installed"'

echo "DONE $OUT"
