# R5 - Vendor Debian/Ubuntu baseline

- Date: 2026-11-29
- Status: cancelled (2026-12-09). Owner decision: stay on Armbian to avoid vendor lock-in. Preparation remains archived. Run only if the Armbian path fails.
- Uncertainty: U6, U7

## Question

What performance and stability does the vendor Orange Pi Debian/Ubuntu image provide for local LLM use?

## Why first

Vendor image is the lowest-risk path for GPU userspace and vendor kernel support.

## Pre-hardware preparation

- [x] Runbook: `docs/runbooks/vendor-baseline.md`
- [x] Baseline script: `scripts/collect-baseline.sh`
- [x] GPU/Vulkan script: `scripts/check-gpu-vulkan.sh`
- [x] llama.cpp install script: `scripts/install-llama-cpp.sh`
- [x] Benchmark scripts: `scripts/bench-llm.sh`, `scripts/run-prompts.py`
- [x] Prompt set: `bench/prompts.jsonl`
- [x] Image source note: `docs/research/evidence/2026-11-29-vendor-image-sources.md`
- [x] Exact vendor image file, URL, checksum, release notes recorded
- [x] Exact model file selected and checksum recorded

## Hardware steps

1. Install vendor image recommended for OPi6+ 16GB.
2. Record image version, kernel, GPU/Vulkan packages.
3. Build/install llama.cpp.
4. Run CPU and Vulkan benchmarks with same model/prompt set.
5. Record tok/s, TTFT, RSS, thermals, power notes.

## Output

- `docs/runs/YYYY-MM-DD-vendor-llm.md`

## Exit criteria

- Baseline metrics captured for comparison with Armbian.
