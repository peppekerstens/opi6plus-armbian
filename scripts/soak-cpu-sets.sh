#!/usr/bin/env bash
# CPU llama-bench soak with temp/freq telemetry. Orange Pi 6 Plus tested.
# Usage: soak-cpu-sets.sh MODEL GGUF_DIR BENCH_BIN OUT_DIR [MINUTES_1] [MINUTES_2] [CORES] [THREADS]
# Defaults: 10 min + 5 min, A720 cores (0,1,6-11), 8 threads.
# Runs repeated llama-bench passes (CPU only: -ngl 0 -dev none) and samples
# thermal zones and scaling_cur_freq every 5 s into telemetry-<seg>.csv.
set -u

M="${1:?model gguf path}"
R="${2:?output dir}"
B="${3:-$HOME/opi6plus-armbian/src/llama.cpp/build/bin/llama-bench}"
S1="${4:-10}"
S2="${5:-5}"
CORES="${6:-0,1,6-11}"
T="${7:-8}"
CORE_LIST="${CORES//,/$'\n'}"
CORE_LIST="$(echo "$CORE_LIST" | tr '\n' ' ')"

mkdir -p "$R"
ts() { date -u +%H:%M:%S; }

sample() {
  local out="$1" secs="$2" end=$((SECONDS+secs))
  while [ $SECONDS -lt $end ]; do
    line="$(date -u +%FT%TZ) load=$(cut -d' ' -f1-3 /proc/loadavg)"
    for z in /sys/class/thermal/thermal_zone*; do
      line="$line $(cat "$z/type" 2>/dev/null)=$(cat "$z/temp" 2>/dev/null)"
    done
    for c in $CORE_LIST; do
      line="$line cpu$c=$(cat /sys/devices/system/cpu/cpu$c/cpufreq/scaling_cur_freq 2>/dev/null)"
    done
    echo "$line" >> "$out"
    sleep 5
  done
}

soak() {
  local tag="$1" mins="$2"
  local out="$R/soak-$tag.csv" tel="$R/telemetry-$tag.csv"
  : > "$out"; : > "$tel"
  sample "$tel" "$((mins*60))" &
  local sp=$!
  local end=$((SECONDS+mins*60))
  while [ $SECONDS -lt $end ]; do
    line=$(taskset -c "$CORES" "$B" -m "$M" -p 256 -n 128 -r 1 -t "$T" -ngl 0 -dev none 2>/dev/null \
      | grep -E "pp|tg" | tr -d ' |' | tr '\n' ' ')
    [ -n "$line" ] && echo "$(date -u +%H:%M:%S) $line" >> "$out"
    sleep 2
  done
  wait "$sp"
  echo "soak-$tag done $(ts) iterations=$(wc -l < "$out")"
}

echo "start $(ts) model=$M cores=$CORES threads=$T"
soak "${S1}min" "$S1"
soak "${S2}min" "$S2"
echo "ALL_DONE $(ts)"
