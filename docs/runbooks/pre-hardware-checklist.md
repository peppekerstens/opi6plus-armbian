# Pre-hardware checklist

Use this checklist before the Orange Pi 6 Plus arrives.

## Evidence

- [x] Save Armbian OPi6+ board page HTML.
- [x] Extract CIX ACPI image names from saved page.
- [x] Fetch armbian/os CIX ACPI release assets.
- [x] Trace CIX board/family config in `armbian/build`.
- [x] Record exact Armbian image SHA256 files. (done 2026-12-09: `89285435...7e2a` verified)
- [x] Record vendor image exact file, URL, SHA256, release notes. (done 2026-12-09; vendor run later cancelled by owner)
- [x] Select model GGUF file and record SHA256. (done 2026-12-09; Qwen3-4B-Instruct-2507 Q4_K_M downloaded and verified 2026-12-10)

## Scripts

- [x] `scripts/collect-baseline.sh`
- [x] `scripts/check-gpu-vulkan.sh`
- [x] `scripts/install-llama-cpp.sh`
- [x] `scripts/bench-llm.sh`
- [x] `scripts/run-prompts.py`
- [x] `scripts/soak-llm.sh`
- [x] `scripts/make-run-report.py`
- [x] `scripts/verify-sha256.sh`
- [x] `scripts/fetch-armbian-cix-assets.py`
- [x] `scripts/check-prereqs.sh`

## Human tasks (browser/manual)

1. Open Orange Pi 6 Plus support page and capture exact vendor image metadata.
2. Confirm Armbian board page download links/checksums in browser.
3. Choose test storage, PSU, cooler, and serial console adapter.
