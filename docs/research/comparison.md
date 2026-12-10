# Vendor vs Armbian comparison

- Date: 2026-12-09 (Armbian column updated)
- Status: Armbian measured. Vendor column pending.

## Test matrix

| Check | Vendor Debian/Ubuntu | Armbian CIX ACPI | Notes |
|---|---|---|---|
| Image/version | pending | Armbian 26.11.7 trixie, `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal` | Armbian column from 2026-12-09 run |
| Kernel | pending | `6.18.67-current-cix-p1` (aarch64) | |
| Boot reliable | pending | pass (SSH reachable) | |
| Ethernet | pending | partial (`enp97s0`, `enp49s0`, both `NO-CARRIER`; WiFi used) | |
| NVMe/USB | pending | pass (`nvme0n1` 476.9G, root on `nvme0n1p2`; USB enumerated) | |
| GPU device present | pending | pass (`Mali-G720 MC10`, `panthor`, `renderD128`) | |
| Vulkan works | pending | probe pass, runtime fail (`panvk` `DeviceLostError`) | Not conformant, "testing use only" |
| llama.cpp CPU build | pending | pass (v1.1.1, `1579b02`) | Vulkan build also compiles |
| llama.cpp Vulkan build | pending | fail at runtime | `-ngl 99 -p 512` aborts |
| Prompt tok/s (pp512) | pending | Qwen2.5-1.5B Q4_K_M: 123.51 (A720-only, representative). Qwen3-0.6B Q4_K_M: 185.95 (A720-only, representative). | CPU, `taskset -c 0,1,6-11 -t 8`. Initial no-taskset gave 123.55/186.11 (non-representative). |
| Generation tok/s (tg128) | pending | Qwen2.5-1.5B Q4_K_M: 36.72 (A720-only). Qwen3-0.6B Q4_K_M: 82.10 (A720-only). | CPU, A720-only recommended. |
| TTFT | pending | 0.16-1.52 s (Qwen2.5-1.5B), 0.09-0.55 s (Qwen3-0.6B) | 5 short prompts, server eval, initial run |
| Peak RSS | pending | not recorded | |
| Peak temp | pending | about 52 C (TZTR) during initial bench; 58 C max in dual-host short test | No throttle observed in short tests |
| OOM/crash | pending | Vulkan `DeviceLost` crash; CPU path stable | |

## Armbian CPU core-set result (representative)

| Model | A720-only (8t, 0,1,6-11) pp512/tg128 | A520-only (4t, 2-5) pp512/tg128 | All 12 (0-11) pp512/tg128 |
|---|---:|---:|---:|
| Qwen2.5-Coder-1.5B Q4_K_M | 123.51 / 36.72 | 11.68 / 6.34 | 91.18 / 25.82 |
| Qwen3-0.6B Q4_K_M | 185.95 / 82.10 | 15.03 / 14.37 | 125.67 / 51.36 (tg128 noisy) |

- Recommended for one host: A720-only (`taskset -c 0,1,6-11`, 8 threads).
- Do not use all 12 cores for one synchronized llama.cpp job.

## Armbian dual-host result (short test)

Model: Qwen3-0.6B Q4_K_M, CPU only, split sets (A720 `0,1,6-11`, A520 `2-5`).

| Case | pp512 t/s | tg128 t/s |
|---|---:|---:|
| A720 alone | 186.03 | 82.18 |
| A720 during combined | 186.09 | 80.81 |
| A520 alone | 15.10 | 14.23 |
| A520 during combined | 15.07 | 14.34 |

- Combined efficiency: 100.0% (pp512), 98.7% (tg128). A520 wall +0.24%.
- RAM bandwidth was not the bottleneck in this short test. No thermal throttle observed.
- Limit: short run, one model, no DDR PMU. Repeat on longer/larger-model run before production.

## Armbian notes

- CPU path is usable. The Vulkan path is not usable on this stack.
- Vulkan probe: `vulkaninfo` reports `Mali-G720 MC10` (panvk), Mesa 26.1.6. llama.cpp sees the GPU.
- Vulkan failure: `vk::DeviceLostError: ErrorDeviceLost` in `ggml-vulkan.cpp:355` (`waitForFences`). `llama-server` returns HTTP 500 and exits on the first request.
- Tiny Vulkan run (`-p 32 -n 16`) completes at about 3.2 t/s. That is about 11x slower than CPU, with no stability.
- CPU topology: A520 = CPUs 2-5, A720 = CPUs 0,1,6-11. A720 max freq is not uniform (2200-2600 MHz by pair).
- Source: `docs/runs/2026-12-09-armbian-baseline.md`, `docs/runs/2026-12-09-armbian-cpu-sets-dualhost.md`.

## Decision rule

- Prefer vendor image if it is the only stable LLM path.
- Prefer Armbian if boot, GPU/Vulkan, and LLM metrics are stable and comparable.
- Keep both paths documented.
