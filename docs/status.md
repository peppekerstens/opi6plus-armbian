# Status

Date: 2026-12-09

## Goal

Test Armbian on Orange Pi 6 Plus 16GB (CIX P1 / CD8180 / Sky1).

## Current findings

| Finding | Confidence | Evidence |
|---|---|---|
| Armbian publishes an OPi6+ image through the `Cix-acpi` board target | High | `docs/research/R1-armbian-artifact-confirmation.md`, board page, archive `.sha` |
| Selected image is `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` | High | SHA256 `89285435f423991060e19441619cc41d2a0e0c1ff6593e14c064ca54abea7e2a`, verified |
| Board support is community level, maintainer Mecid (`HeyMeco`) | High | `https://www.armbian.com/orangepi-6-plus/`, `config/boards/cix-acpi.conf` |
| CIX P1 ACPI support exists in `armbian/build` | High | `config/sources/families/cix-p1.conf`, [armbian/build#9854](https://github.com/armbian/build/pull/9854) |
| No dedicated OPi6+ board file exists. The generic `cix-acpi` target serves the board | High | 459 board files scanned, only `cix-acpi.conf` matches |
| Armbian build command is known | High | `./compile.sh build BOARD=cix-acpi BRANCH=current RELEASE=trixie BUILD_MINIMAL=yes`, see R2 |
| Vendor v1.0.2 images are identified with SHA256 | High | `docs/research/evidence/2026-11-29-vendor-image-sources.md` |
| Model files are pinned with SHA256 and llama.cpp tag `v1.1.1` | High | `docs/research/evidence/2026-11-29-model-candidates.md` |
| GPU/Vulkan/LLM on Armbian OPi6+ works | Unknown | No hardware run yet. See `docs/research/2026-11-29-gpu-npu-blockers.md`. |
| NPU path to llama.cpp exists | No | No CIX reference found. See `docs/research/2026-11-29-npu-llama-path.md`. |

## Correction

An earlier note said Armbian had no OPi6+ support. That statement was too strong. CIX P1 support exists in Armbian build. OPi6+ appears as CIX ACPI images. Hardware behavior remains unconfirmed.

## Ready before hardware

- Pre-hardware plan: `docs/plans/2026-11-29-pre-hardware-plan.md`
- Runbooks: `docs/runbooks/vendor-baseline.md`, `docs/runbooks/armbian-baseline.md`
- Scripts: `scripts/collect-baseline.sh`, `scripts/check-gpu-vulkan.sh`, `scripts/install-llama-cpp.sh`, `scripts/bench-llm.sh`, `scripts/soak-llm.sh`
- Benchmark set: `bench/prompts.jsonl`
- Selected Armbian image and checksum: `docs/research/R1-armbian-artifact-confirmation.md`
- Vendor image facts: `docs/research/evidence/2026-11-29-vendor-image-sources.md`
- Pinned models: `docs/research/evidence/2026-11-29-model-candidates.md`

## Phase 0 state

All Phase 0 items are done. See `docs/plans/2026-11-29-pre-hardware-plan.md`.

## Next checks

1. On hardware arrival, verify the saved Armbian and vendor SHA256 values.
2. Run the vendor baseline first. Record the exact image file and checksum.
3. Run the Armbian CIX ACPI baseline. Record boot output and device inventory.
4. Run R6 soak before any deployment decision.
5. Keep the NPU out of the LLM gate. Revisit only after stable driver and runtime evidence.
