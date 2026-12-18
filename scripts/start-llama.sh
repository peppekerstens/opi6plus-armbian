#!/bin/bash
# Serve MiniCPM5-15B-A2.5B-Q4_K_M on the Orange Pi 6 Plus (cix-acpi).
# CPU-only build, 8 Cortex-A720 cores (0,1,6-11). Do not use all 12 cores
# for one synchronized job (slower, see docs/runbooks/armbian-baseline.md).
#
# Flag set of 2026-12-18:
#   --reasoning off            model does not think by template default
#   --cache-ram 2048           prompt cache capped at 2 GB (board has 15.7 GB RAM)
#   --cache-type-k/v q8_0      quantized KV cache, less RAM and bandwidth
#   -c 16384                   context window 16k
#
# Do NOT add --no-reasoning-preserve: tested 2026-12-18, it made the model
# noticeably dumber. Reasoning preservation stays at its template default.
taskset -c 0,1,6-11 $HOME/opi6plus-armbian/src/llama.cpp/build-cpu/bin/llama-server \
  -m $HOME/models/MiniCPM5-15B-A2.5B-Q4_K_M.gguf -ngl 0 -dev none \
  --host 0.0.0.0 --port 8093 --reasoning off \
  --cache-ram 2048 --cache-type-k q8_0 --cache-type-v q8_0 \
  -c 16384 -t 8 --parallel 1
