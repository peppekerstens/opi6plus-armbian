# Status

Date: 2026-11-29

## Goal

Test Armbian on Orange Pi 6 Plus 16GB (CIX P1 / CD8180 / Sky1).

## Current findings

| Finding | Confidence | Evidence |
|---|---|---|
| Armbian CIX P1 family support exists in `armbian/build` | High | `config/sources/families/cix-p1.conf`, CIX kernel configs/patches |
| Armbian merged CIX P1 ACPI support | High | [armbian/build#9854](https://github.com/armbian/build/pull/9854), merged 2026-06-22 |
| CIX P1 ACPI tracker includes Orange Pi 6 Plus | High | [armbian/build#8363](https://github.com/armbian/build/issues/8363), closed 2026-06-22 |
| Armbian OPi6+ board page exists and lists CIX ACPI images | Medium | `docs/research/evidence/2026-11-29-armbian-orangepi6-plus-page.html`, 8 image names extracted |
| OPi6+ uses generic `Cix-ACPI` board config | Medium | `config/boards/cix-acpi.conf`, no dedicated `orangepi-6-plus` board file found |
| GPU/Vulkan/LLM on Armbian OPi6+ works | Unknown | No hardware run yet. See `docs/research/2026-11-29-gpu-npu-blockers.md`. |
| NPU path to llama.cpp exists | No | No CIX reference found. See `docs/research/2026-11-29-npu-llama-path.md`. |

## Correction

An earlier note said Armbian had no OPi6+ support. That statement was too strong. CIX P1 support exists in Armbian build. OPi6+ appears as CIX ACPI images. Hardware behavior remains unconfirmed.

## Ready before hardware

- Pre-hardware plan: `docs/plans/2026-11-29-pre-hardware-plan.md`
- Runbooks: `docs/runbooks/vendor-baseline.md`, `docs/runbooks/armbian-baseline.md`
- Scripts: `scripts/collect-baseline.sh`, `scripts/check-gpu-vulkan.sh`, `scripts/install-llama-cpp.sh`, `scripts/bench-llm.sh`, `scripts/soak-llm.sh`
- Benchmark set: `bench/prompts.jsonl`

## Next checks

1. Complete R1. Save image URLs and checksums from Armbian download API or mirror.
2. Complete R5 prep. Record vendor image URL/checksum and select model.
3. On hardware arrival, run vendor baseline first, then Armbian CIX ACPI.
4. Run R6 soak before any deployment decision.
5. Keep NPU out of LLM gate. Revisit only after stable driver/runtime evidence.
