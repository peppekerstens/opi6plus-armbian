#!/usr/bin/env bash
set -euo pipefail

# Collect baseline system information for Orange Pi 6 Plus bring-up.
# Safe: read-only commands. Writes logs under ./results/<timestamp>/.

usage() {
  cat <<'USAGE'
Usage: scripts/collect-baseline.sh [--out DIR]

Options:
  --out DIR   Output directory (default: results/baseline-YYYYmmdd-HHMMSS)
USAGE
}

OUT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --out) OUT="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

TS="$(date -u +%Y%m%d-%H%M%SZ)"
OUT="${OUT:-results/baseline-$TS}"
mkdir -p "$OUT"

log() { printf '[%s] %s\n' "$(date -u +%H:%M:%S)" "$*"; }
run() {
  local name="$1"; shift
  log "RUN $name"
  ( "$@" ) >"$OUT/$name.txt" 2>&1 || echo "exit=$?" >>"$OUT/$name.txt"
}

run uname uname -a
run os-release cat /etc/os-release
run lscpu lscpu
run meminfo cat /proc/meminfo
run free free -h
run lsblk lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL
run ip ip a
run lspci lspci -nnk
run lsusb lsusb
run dmesg dmesg -T
run journalctl-err journalctl -b -p err --no-pager
run thermal bash -lc 'for z in /sys/class/thermal/thermal_zone*; do echo "== $z =="; cat "$z/type" 2>/dev/null; cat "$z/temp" 2>/dev/null; done'
run cpufreq bash -lc 'for c in /sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq; do echo "== $c =="; cat "$c"; done | head -n 200'

{
  echo "timestamp_utc=$TS"
  echo "hostname=$(hostname)"
  echo "kernel=$(uname -r)"
  echo "arch=$(uname -m)"
} >"$OUT/meta.env"

log "DONE $OUT"
