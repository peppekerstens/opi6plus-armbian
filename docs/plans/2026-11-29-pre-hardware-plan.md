# Pre-hardware plan (AI-guided, human-readable)

- Date: 2026-11-29 (updated 2026-12-09)
- Goal: prepare everything possible before Orange Pi 6 Plus hardware arrives. The board is the intended small-brain host for the Alpha robot project.
- Audience: human operator + AI assistant.

## How to use this plan

1. Work top to bottom. Mark each item done in a run log.
2. Keep evidence. Save command output, URLs, checksums, and screenshots.
3. Do not guess. If a step cannot be confirmed, record it as unknown.
4. Run destructive commands only on the target test device.

## Phase 0 - Research closure (can do now)

| ID | Task | Output | Status |
|---|---|---|---|
| P0.1 | Confirm Armbian OPi6+ board page and capture HTML | `docs/research/evidence/2026-11-29-armbian-orangepi6-plus-page.html` | done |
| P0.2 | Record image inventory from board page | `docs/research/R1-armbian-artifact-confirmation.md` | done |
| P0.3 | Trace Armbian build config (`cix-acpi.conf`, `cix-p1.conf`) | `docs/research/R2-build-config-trace.md` | done |
| P0.4 | Record Armbian image assets and checksums | `docs/research/evidence/2026-11-29-armbian-os-cix-assets.md` | done |
| P0.5 | Identify vendor image download sources | `docs/research/evidence/2026-11-29-vendor-image-sources.md` | done |
| P0.6 | Define model/prompt benchmark set | `bench/prompts.jsonl`, `docs/research/evidence/2026-11-29-model-candidates.md` | done |
| P0.7 | Prepare scripts and runbooks | `scripts/`, `docs/runbooks/` | done |

## Phase 1 - Vendor baseline (CANCELLED 2026-12-09)

Owner decision: stay on Armbian, minimize vendor lock-in. Slower or less supported is acceptable. Do not run this phase unless the Armbian path fails.

| ID | Task | Output |
|---|---|---|
| P1.1 | Flash vendor Debian/Ubuntu image, verify checksum | run log |
| P1.2 | Run `scripts/collect-baseline.sh` | run log + artifacts |
| P1.3 | Run `scripts/check-gpu-vulkan.sh` | GPU/Vulkan report |
| P1.4 | Build/install llama.cpp with `scripts/install-llama-cpp.sh` | install log |
| P1.5 | Run `scripts/bench-llm.sh` (CPU, then Vulkan if available) | benchmark CSV/JSON |
| P1.6 | Record in `docs/runs/YYYY-MM-DD-vendor-llm.md` | run report |

## Phase 2 - Armbian baseline (after R1/R5)

| ID | Task | Output |
|---|---|---|
| P2.1 | Select Armbian CIX ACPI image, verify checksum | run log |
| P2.2 | Flash and boot, capture serial/HDMI logs | boot artifacts |
| P2.3 | Run baseline/gpu/llm scripts | reports |
| P2.4 | Compare with vendor in `docs/research/comparison.md` | comparison table |

Status 2026-12-10: P2.1-P2.3 done (see `docs/runs/2026-12-09-armbian-baseline.md`, `docs/runs/2026-12-09-armbian-cpu-sets-dualhost.md`). P2.5 (Qwen3-4B verify + 10+5 min soak) done 2026-12-10. P2.4 partial: Armbian side filled, vendor side cancelled by owner.

## Phase 3 - Soak and decision

| ID | Task | Output |
|---|---|---|
| P3.1 | Run `scripts/soak-llm.sh` 30-60 min on best candidate | soak report |
| P3.2 | Write decision in `docs/decisions/` | decision record |
| P3.3 | Feed result to the `proj:alpha` hub / `proj:alpha` hub repo | cross-repo link |

Status 2026-12-10: P3.1 partially done (10+5 min soak on Qwen3-4B passed, stable 15.04-15.09 tg128, peak 64 C). A 30-60 min run is still open. P3.2 and P3.3 pending.

## Current next steps (2026-12-10)

Note: steps 1-2 are deferred by the owner (2026-12-10). Start them only on request.

1. Deploy the `proj:alpha` small-brain service on this board: CPU-only `llama-server`, Qwen3-4B-Instruct-2507 Q4_K_M, `taskset -c 0,1,6-11 -t 8`, port 8080.
2. Run the 30-60 min soak (P3.1) with that exact service pattern (`scripts/soak-cpu-sets.sh`), then write `docs/decisions/2026-12-XX-armbian-llm-host.md` (P3.2).
3. Retest Vulkan only after a Mesa/panvk update. Track, do not fix (parity list below).
4. Track the netplan `ssid=P"..."` quoting bug (netplan 1.1.2-7). The wpa drop-in masks it.
5. Qwen3-4B answered `17*23` as `401` twice (CPU-only build, clean board). Watch how this behaves in `proj:alpha` prompts.

## Prepared artifacts

- Scripts: `scripts/collect-baseline.sh`, `scripts/check-gpu-vulkan.sh`, `scripts/install-llama-cpp.sh`, `scripts/bench-llm.sh`, `scripts/soak-llm.sh`, `scripts/verify-sha256.sh`, `scripts/fetch-armbian-cix-assets.py`, `scripts/check-prereqs.sh`.
- Runbooks: `docs/runbooks/vendor-baseline.md`, `docs/runbooks/armbian-baseline.md`, `docs/runbooks/pre-hardware-checklist.md`.
- Bench set: `bench/prompts.jsonl`, `bench/README.md`.
- Templates: `docs/runs/TEMPLATE.md`.

## Operator notes

- The AI can generate commands, check output, and fill report templates.
- The human handles physical steps: flash media, power, serial cable, BIOS, network.
- Before running any script, read it. Scripts log commands and avoid destructive defaults.

## Armbian functional parity tracking (low priority)

Track these items as status notes only. This work has low priority because of other duties.

- Vulkan runtime stability on Panthor and panvk. Current state: the CPU path works. The Vulkan probe works. `llama.cpp` Vulkan fails at runtime with `vk::DeviceLostError` / DeviceLost.
- CIX NPU driver, runtime, and userspace path for LLM use. Current state: no proven `llama.cpp` NPU path exists. Armbian CIX config blacklists the AIPU driver by default. Stability and open issues remain. Keep the NPU out of the LLM gate.
- General driver and board-feature parity on Armbian CIX/Sky1.

Action: track upstream progress (Armbian, Mesa/panvk, CIX kernel/driver/userspace). Maybe contribute later, but only if time allows. No commitment and no schedule.
