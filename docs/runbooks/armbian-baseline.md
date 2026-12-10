# Runbook: Armbian baseline

## Purpose

Test the Armbian CIX ACPI image on Orange Pi 6 Plus and compare with the vendor baseline.

## Preconditions

- R1 confirms the image/checksum.
- Vendor baseline (R5) completed, or explicitly deferred.
- Serial console preferred for first boot.
- SD install and SSH access ready. Use `docs/runbooks/armbian-sd-install.md`.

## Steps

1. Download the selected CIX ACPI image and verify checksum.
2. Flash to SD/NVMe. Record media and image. For the exact first-run steps, use `docs/runbooks/armbian-sd-install.md`.
3. Boot and capture first boot logs.
4. Copy scripts to the board and run:
   ```sh
   bash scripts/collect-baseline.sh --out results/armbian-baseline
   bash scripts/check-gpu-vulkan.sh results/armbian-gpu
   ```
5. Copy results back to the workstation (example):
   ```sh
   scp -r <user>@<opi6plus-ip>:~/opi6plus-armbian/results/armbian-baseline /tmp/opencode/opi6plus-results-$(date +%F)/
   scp -r <user>@<opi6plus-ip>:~/opi6plus-armbian/results/armbian-gpu /tmp/opencode/opi6plus-results-$(date +%F)/
   ```
6. If GPU/Vulkan looks viable, build llama.cpp and run the LLM bench (Phase 2.3). Record all commands and output:
   ```sh
   sudo apt update
   sudo apt install -y vulkan-tools mesa-vulkan-drivers libvulkan-dev \
     cmake build-essential git curl wget python3 ca-certificates pkg-config
   bash scripts/install-llama-cpp.sh --dir "$HOME/src/llama.cpp" --vulkan
   bash scripts/bench-llm.sh --llama-dir "$HOME/src/llama.cpp" --model /path/model.gguf --server http://127.0.0.1:8080/v1 --out results/armbian-llm-bench
   ```
   If the Vulkan run fails with `vk::DeviceLostError: ErrorDeviceLost` (seen with panvk 26.1.6), do not debug the build. This is a Mesa driver limit. A crash can also hang the `panthor` kernel driver: GPU workers stay in `D` state and any tool opening `renderD128` blocks or crawls, even with `-ngl 0`. Only a reboot recovers. Do not repeat `-ngl 99` probes on a board you need. Fall back to CPU:
   ```sh
   # Build a CPU-only binary (required for serving on this board).
   # Always pass -dev none for llama-bench runs on a Vulkan build.
   cmake -B build-cpu -DCMAKE_BUILD_TYPE=Release -DGGML_VULKAN=OFF
   cmake --build build-cpu -j8
   ./build-cpu/bin/llama-bench -m /path/model.gguf -t 8
   ```
   Warning: on a Vulkan-enabled build, `llama-server`/`llama-cli` can crawl on this board even with `-ngl 0` (GPU fence waits; main thread stuck in `drm_syncobj_array_wait_timeout`). Verified for Qwen3-4B at 0.32 t/s. Small models were unaffected on 2026-12-09, so do not trust a single-model test. `GGML_VK_DISABLE=1` does not prevent it. Always serve from the CPU-only build.
   If inference tools run far below `llama-bench -dev none` speed, check `ps -eo stat,comm | grep "^D"` for stuck `panthor` workers first.
   Use 8 threads on A720 cores for one host: `taskset -c 0,1,6-11 ... -t 8`. Do not use all 12 cores for one synchronized job (slower). For two hosts, split CPU sets (A720 `0,1,6-11`, A520 `2-5`). Record the failure and the CPU numbers. See `docs/runs/2026-12-09-armbian-baseline.md` and `docs/runs/2026-12-09-armbian-cpu-sets-dualhost.md`.
7. Create report:
   ```sh
   python3 scripts/make-run-report.py --kind armbian-baseline
   ```
8. Compare with vendor in `docs/research/comparison.md`.

## Pass signal

- Boot reaches login.
- Network/storage/thermal data captured.
- LLM bench completed or failure cause recorded with evidence.
