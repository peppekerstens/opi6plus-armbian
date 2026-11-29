# Pre-hardware plan (AI-guided, human-readable)

- Date: 2026-11-29
- Goal: prepare everything possible before Orange Pi 6 Plus hardware arrives.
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
| P0.2 | Record image inventory from board page | `docs/research/R1-armbian-artifact-confirmation.md` | done (partial) |
| P0.3 | Trace Armbian build config (`cix-acpi.conf`, `cix-p1.conf`) | `docs/research/R2-build-config-trace.md` | done |
| P0.4 | Record armbian/os release assets for CIX ACPI | `docs/research/evidence/2026-11-29-armbian-os-cix-assets.md` | done (partial) |
| P0.5 | Identify vendor image download sources | `docs/research/evidence/2026-11-29-vendor-image-sources.md` | done (partial) |
| P0.6 | Define model/prompt benchmark set | `bench/prompts.jsonl`, `docs/research/evidence/2026-11-29-model-candidates.md` | done (draft) |
| P0.7 | Prepare scripts and runbooks | `scripts/`, `docs/runbooks/` | done |

## Phase 1 - Vendor baseline (first on hardware)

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

## Phase 3 - Soak and decision

| ID | Task | Output |
|---|---|---|
| P3.1 | Run `scripts/soak-llm.sh` 30-60 min on best candidate | soak report |
| P3.2 | Write decision in `docs/decisions/` | decision record |
| P3.3 | Feed result to <proj:alpha> / <proj:alpha> | cross-repo link |

## Prepared artifacts

- Scripts: `scripts/collect-baseline.sh`, `scripts/check-gpu-vulkan.sh`, `scripts/install-llama-cpp.sh`, `scripts/bench-llm.sh`, `scripts/soak-llm.sh`, `scripts/verify-sha256.sh`, `scripts/fetch-armbian-cix-assets.py`, `scripts/check-prereqs.sh`.
- Runbooks: `docs/runbooks/vendor-baseline.md`, `docs/runbooks/armbian-baseline.md`, `docs/runbooks/pre-hardware-checklist.md`.
- Bench set: `bench/prompts.jsonl`, `bench/README.md`.
- Templates: `docs/runs/TEMPLATE.md`.

## Operator notes

- The AI can generate commands, check output, and fill report templates.
- The human handles physical steps: flash media, power, serial cable, BIOS, network.
- Before running any script, read it. Scripts log commands and avoid destructive defaults.
