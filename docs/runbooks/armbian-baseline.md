# Runbook: Armbian baseline

## Purpose

Test the Armbian CIX ACPI image on Orange Pi 6 Plus and compare with the vendor baseline.

## Preconditions

- R1 confirms the image/checksum.
- Vendor baseline (R5) completed, or explicitly deferred.
- Serial console preferred for first boot.

## Steps

1. Download the selected CIX ACPI image and verify checksum.
2. Flash to SD/NVMe. Record media and image.
3. Boot and capture first boot logs.
4. Run:
   ```sh
   bash scripts/collect-baseline.sh --out results/armbian-baseline
   bash scripts/check-gpu-vulkan.sh results/armbian-gpu
   ```
5. If GPU/Vulkan looks viable, build llama.cpp and run bench:
   ```sh
   bash scripts/install-llama-cpp.sh --dir "$HOME/src/llama.cpp" --vulkan
   bash scripts/bench-llm.sh --llama-dir "$HOME/src/llama.cpp" --model /path/model.gguf --server http://127.0.0.1:8080/v1 --out results/armbian-bench
   ```
6. Create report:
   ```sh
   python3 scripts/make-run-report.py --kind armbian-baseline
   ```
7. Compare with vendor in `docs/research/comparison.md`.

## Pass signal

- Boot reaches login.
- Network/storage/thermal data captured.
- LLM bench completed or failure cause recorded with evidence.
