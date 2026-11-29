# Runbook: vendor baseline

## Purpose

Capture the first useful Orange Pi 6 Plus LLM baseline on vendor Debian/Ubuntu.

## Preconditions

- OPi6+ 16GB hardware, PSU, cooling, SD/NVMe.
- Vendor image downloaded and checksum verified.
- Serial console or HDMI+keyboard available.
- Network access for package install.

## Steps

1. Flash the vendor image. Record image name, source URL, checksum.
2. Boot and log in. Set hostname to a test name if needed.
3. Copy this repo to the board or clone it.
4. Run:
   ```sh
   bash scripts/collect-baseline.sh --out results/vendor-baseline
   bash scripts/check-gpu-vulkan.sh results/vendor-gpu
   ```
5. Build llama.cpp:
   ```sh
   bash scripts/install-llama-cpp.sh --dir "$HOME/src/llama.cpp" --vulkan
   ```
6. Start `llama-server` with the selected model. Record full command.
7. Run benchmark:
   ```sh
   bash scripts/bench-llm.sh --llama-dir "$HOME/src/llama.cpp" --model /path/model.gguf --server http://127.0.0.1:8080/v1 --out results/vendor-bench
   ```
8. Create report:
   ```sh
   python3 scripts/make-run-report.py --kind vendor-llm
   ```
9. Fill the report with metrics, logs, and failures.

## Pass signal

- Baseline artifacts saved.
- GPU/Vulkan status captured.
- At least one CPU or Vulkan LLM benchmark completed.
