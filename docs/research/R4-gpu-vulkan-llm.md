# R4 - GPU, Vulkan, and LLM

- Date: 2026-11-29
- Status: done 2026-12-10. Vulkan probe passes, runtime fails (panvk DeviceLost, driver hangs). CPU-only build is the serving path. See run report Tests 2 and 5.
- Uncertainty: U4, U7

## Question

Can Armbian on Orange Pi 6 Plus run a local LLM with useful speed?

## Prerequisites

- R3 baseline boot passes or reaches shell.

## Test steps

1. Identify GPU stack: kernel modules, `/dev/dri`, Mesa, Panthor/mali_kbase.
2. Run `vulkaninfo --summary` if available.
3. Build llama.cpp with CPU and Vulkan paths as available.
4. Run the same model and prompt set used in vendor baseline.
5. Record: tok/s, TTFT, RSS, temperature, throttling, errors.
6. Compare against vendor Debian/Ubuntu result.

## Output

- `docs/runs/YYYY-MM-DD-armbian-llm.md`

## Exit criteria

- Pass: stable run with measured metrics.
- Fail: no usable GPU path, crashes, or unacceptable performance.
