#!/usr/bin/env bash
set -euo pipefail

# Build llama.cpp on the target board. Run on Orange Pi 6 Plus, not on dev laptop.
# Review before running. Installs packages and compiles source.

usage() {
  cat <<'USAGE'
Usage: scripts/install-llama-cpp.sh [--dir DIR] [--ref REF] [--vulkan] [--cpu]

Options:
  --dir DIR   Install/build directory (default: $HOME/src/llama.cpp)
  --ref REF   Git ref/commit/tag (default: main)
  --vulkan    Build with Vulkan backend (-DGGML_VULKAN=ON)
  --cpu       Build CPU-only (default if no --vulkan)
USAGE
}

DIR="$HOME/src/llama.cpp"
REF="main"
VULKAN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) DIR="${2:-}"; shift 2 ;;
    --ref) REF="${2:-}"; shift 2 ;;
    --vulkan) VULKAN=1; shift ;;
    --cpu) VULKAN=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

log() { printf '[%s] %s\n' "$(date -u +%H:%M:%S)" "$*"; }

log "Install build dependencies (Debian/Ubuntu)"
sudo apt-get update
sudo apt-get install -y git build-essential cmake pkg-config curl ca-certificates \
  libcurl4-openssl-dev libvulkan-dev vulkan-tools glslc

mkdir -p "$(dirname "$DIR")"
if [[ -d "$DIR/.git" ]]; then
  log "Update existing repo $DIR"
  git -C "$DIR" fetch --all --tags
else
  log "Clone llama.cpp"
  git clone https://github.com/ggml-org/llama.cpp "$DIR"
fi

git -C "$DIR" checkout "$REF"
git -C "$DIR" submodule update --init --recursive

BUILD="$DIR/build"
if [[ "$VULKAN" -eq 1 ]]; then
  log "Configure Vulkan build"
  cmake -S "$DIR" -B "$BUILD" -DGGML_VULKAN=ON -DCMAKE_BUILD_TYPE=Release
else
  log "Configure CPU build"
  cmake -S "$DIR" -B "$BUILD" -DCMAKE_BUILD_TYPE=Release
fi

cmake --build "$BUILD" -j"$(nproc)"
log "Built binaries in $BUILD/bin"
"$BUILD/bin/llama-server" --version || true
