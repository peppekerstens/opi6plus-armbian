# Status

Date: 2026-12-10

## Goal

Test Armbian on Orange Pi 6 Plus 16GB (CIX P1 / CD8180 / Sky1). Primary purpose: small-brain host for the `proj:alpha` robot. Network IDs: `docs/references/home-network.md`.

## Current findings

| Finding | Confidence | Evidence |
|---|---|---|
| Armbian publishes an OPi6+ image through the `Cix-acpi` board target | High | `docs/research/R1-armbian-artifact-confirmation.md`, board page, archive `.sha` |
| Selected image is `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` | High | SHA256 `89285435f423991060e19441619cc41d2a0e0c1ff6593e14c064ca54abea7e2a`, verified |
| Board support is community level, maintainer Mecid (`HeyMeco`) | High | `https://www.armbian.com/orangepi-6-plus/`, `config/boards/cix-acpi.conf` |
| CIX P1 ACPI support exists in `armbian/build` | High | `config/sources/families/cix-p1.conf`, [armbian/build#9854](https://github.com/armbian/build/pull/9854) |
| No dedicated OPi6+ board file exists. The generic `cix-acpi` target serves the board | High | 459 board files scanned, only `cix-acpi.conf` matches |
| Armbian build command is known | High | `./compile.sh build BOARD=cix-acpi BRANCH=current RELEASE=trixie BUILD_MINIMAL=yes`, see R2 |
| Vendor v1.0.2 images have known SHA256 values | High | `docs/research/evidence/2026-11-29-vendor-image-sources.md` |
| Model files and llama.cpp tag `v1.1.1` have pinned SHA256 values | High | `docs/research/evidence/2026-11-29-model-candidates.md` |
| Armbian boots on OPi6+ and the board accepts SSH | High | `docs/runs/2026-12-09-armbian-baseline.md` (the board user at `host:opi6plus` (IDs in `docs/references/home-network.md`), `cix-acpi`) |
| Baseline hardware and GPU probes exist | High | `/tmp/opencode/opi6plus-results-2026-12-09` (30 files), summary in run report |
| CPU topology is A520=CPUs 2-5, A720=CPUs 0,1,6-11; A720 max freq is not uniform | High | `docs/runs/2026-12-09-armbian-cpu-sets-dualhost.md`, `/proc/cpuinfo` + cpufreq |
| GPU device, render node and Vulkan probe pass | High | `vulkaninfo` reports `Mali-G720 MC10` (panvk), Mesa 26.1.6. `panthor` loaded. See run report. |
| llama.cpp CPU bench works on Armbian | High | A720-only (representative): Qwen2.5-1.5B 123.51/36.72 t/s, Qwen3-0.6B 185.95/82.10 t/s, Qwen3-4B 43.65/15.09 t/s (pp512/tg128). Initial no-taskset runs marked non-representative. |
| A720-only is best for one host; all 12 cores are slower | High | Qwen2.5 all-12: 91.18/25.82 t/s. Qwen3 all-12: 125.67/51.36 (tg128 noisy). A520 slows sync. |
| Two split CPU hosts run near full throughput; no RAM bottleneck in short test | High | Qwen3-0.6B combined vs isolated: pp512 100.0%, tg128 98.7%; wall +0.24%; max 58 C; no DDR PMU. |
| llama.cpp Vulkan bench fails at runtime | High | `vk::DeviceLostError: ErrorDeviceLost` at `-ngl 99 -p 512`. Tiny 32/16 run about 3.2 t/s. `llama-server` exits on first request. |
| Vulkan build also poisons CPU serving for the 4B model; CPU-only build is the fix | High | With Vulkan compiled in, `llama-server` decodes Qwen3-4B at 0.32 t/s even with `-ngl 0` (GPU fence wait). CPU-only build (`-DGGML_VULKAN=OFF`): prompt 44.01 t/s, decode 15.10 t/s. Small models served fine on the Vulkan build on 2026-12-09, so the effect is model/size dependent. Use the CPU-only build for serving regardless. See Test 5 in the run report. |
| Vulkan crash can hang the panthor driver board-wide | High | After an `ErrorDeviceLost` abort, `panthor-csf-sched` and `panthor-reset-wq` workers sat in `D` state. Tools opening `renderD128` crawled (0.32 t/s) or stuck at `rpm_resume`. Recovery: reboot. Use `-dev none` for CPU runs. See `docs/runs/2026-12-09-armbian-baseline.md`. |
| NPU path to llama.cpp exists | No | No CIX reference found. See `docs/research/2026-11-29-npu-llama-path.md`. |

## Correction

An earlier note said Armbian had no OPi6+ support. That statement was too strong. CIX P1 support exists in Armbian build. OPi6+ appears as CIX ACPI images. Hardware behavior still needs more evidence.

## Ready before hardware

- Pre-hardware plan: `docs/plans/2026-11-29-pre-hardware-plan.md`
- Runbooks: `docs/runbooks/armbian-sd-install.md`, `docs/runbooks/vendor-baseline.md`, `docs/runbooks/armbian-baseline.md`
- Scripts: `scripts/make-armbian-first-run.sh`, `scripts/collect-baseline.sh`, `scripts/check-gpu-vulkan.sh`, `scripts/install-llama-cpp.sh`, `scripts/bench-llm.sh`, `scripts/soak-llm.sh`, `scripts/soak-cpu-sets.sh`, `scripts/sanity-prompts.py`
- Benchmark set: `bench/prompts.jsonl`
- Selected Armbian image and checksum: `docs/research/R1-armbian-artifact-confirmation.md`
- Vendor image facts: `docs/research/evidence/2026-11-29-vendor-image-sources.md`
- Pinned models: `docs/research/evidence/2026-11-29-model-candidates.md`

## Phase state

- Phase 0: done.
- Phase 2.1 (SD install): done on 2026-12-09.
- Phase 2.2 (baseline): done on 2026-12-09. Artifacts: `/tmp/opencode/opi6plus-results-2026-12-09`.
- Phase 2.3 (LLM bench): done on 2026-12-09. CPU path usable. Vulkan path blocked by panvk `DeviceLost`. See `docs/runs/2026-12-09-armbian-baseline.md`.
- Phase 2.4 (CPU core-set + dual-host): done on 2026-12-09. A720-only best for one host. Split A720+A520 near-full combined throughput in short test. See `docs/runs/2026-12-09-armbian-cpu-sets-dualhost.md`.
- Phase 2.5 (Qwen3-4B verify + short soak): done on 2026-12-10. `pp512 43.65`, `tg128 15.09` t/s. 10+5 min soak stable, peak 64 C, no throttle. Root cause of server slowness found (Vulkan-enabled build). See Test 5 in the run report.
- Board operations 2026-12-10: reboot after driver hang. Rogue the home SSID (`net:home-ssid`) AP excluded via `bssid_blacklist` with a persistent drop-in. See the run report.

## Decision

- Armbian is the target OS for this board. The owner accepts a slower or less supported path to avoid vendor lock-in (owner statement, 2026-12-09).
- One host: CPU only, pin to A720 cores (`taskset -c 0,1,6-11`, 8 threads).
- Do not use all 12 cores for one synchronized llama.cpp job (slower, Qwen3 tg128 noisy).
- Two hosts on one board: split CPU sets (A720 `0,1,6-11`, A520 `2-5`). Short test showed no RAM bottleneck and no throttle.
- Serve from a CPU-only llama.cpp build (`-DGGML_VULKAN=OFF`). The Vulkan-enabled build can crawl on large models even with `-ngl 0`.
- Keep the Vulkan build only for a later panvk retest. Do not block work on Vulkan. The failure is at Mesa panvk driver level.
- Treat the dual-host result as short-run evidence only. Repeat on a longer run before production use.
- Vendor baseline (R5): cancelled. Not to be run unless the Armbian path fails. The board stays on Armbian.

## Next checks

1. Deferred by owner (2026-12-10): deploy the `proj:alpha` small-brain service on this board (CPU-only `llama-server`, Qwen3-4B, A720 pin, port 8080). Link the result to ``proj:alpha` hub repo`.
2. Deferred by owner (2026-12-10): run a long soak (30-60 min) with the production service pattern before the deployment sign-off. Use `scripts/soak-cpu-sets.sh`.
3. Retest Vulkan after a Mesa panvk update.
4. Keep the NPU out of the LLM gate. Revisit only after stable driver and runtime evidence.
5. Track the netplan `ssid=P"..."` quoting bug upstream (netplan 1.1.2-7).
