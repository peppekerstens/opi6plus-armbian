# Forward plan: Orange Pi 6 Plus Armbian evaluation

- Date: 2026-11-29
- Status: superseded by results, 2026-12-10 pass. Armbian viable for CPU LLM. Vendor phase cancelled by owner. See `docs/status.md`.

## Goal

Determine whether Armbian is viable for Orange Pi 6 Plus, with special attention to local LLM use. Intended role: small-brain host for the Alpha robot project.

## Scope

- In scope: Armbian/CIX P1 support status, boot, hardware, GPU/Vulkan, LLM benchmark, stability.
- Out of scope: Alpha product code, robot control, secrets, production deployment.

## Current assessment

### Confirmed

- Armbian CIX P1 family support exists in `armbian/build` (`cix-p1.conf`, CIX kernel configs/patches).
- CIX P1 ACPI support PR #9854 merged; issue #8363 closed and included Orange Pi 6 Plus in scope.

### Uncertain

- Official OPi6+ Armbian image availability and naming.
- Real hardware support on OPi6+.
- GPU/Vulkan/NPU suitability for LLM.
- Performance and thermals under sustained load.

## Risks

| Risk | Impact | Likelihood | Mitigation |
|---|---|---:|---|
| No official OPi6+ image/config | Wasted time, unsupported build path | Medium | R1/R2 confirm artifact and build path before flashing |
| Armbian boots but GPU/Vulkan unusable | LLM too slow on CPU | Medium/High | Run vendor baseline first; keep Armbian as OS track |
| Vendor blobs incompatible with Armbian kernel/userspace | No GPU acceleration | Medium | Record exact kernel/userspace/blob versions; avoid assumptions |
| NPU path immature | No NPU acceleration | High | Treat NPU as optional; do not block on it |
| Thermal/power instability | Unreliable robot host | Medium | R6 soak test before any deployment decision |
| Research drift / stale claims | Bad decisions | Medium | Every report cites primary evidence, date, and confidence |

## Gaps

- No hands-on boot report.
- No image checksum/artifact inventory.
- No GPU/Vulkan capability matrix.
- No LLM benchmark data.
- No vendor vs Armbian comparison.
- No soak test.

## Plan

### Phase 1 - Confirm artifacts (repo-only, now)
1. Complete R1 from a clean network/browser.
2. Complete R2 with `gh`/source trace.
3. Update `docs/status.md` with confirmed/unknown table.

### Phase 2 - Establish vendor baseline (hardware)
1. Run R5 on vendor Debian/Ubuntu.
2. Capture LLM CPU and Vulkan metrics.
3. Save raw logs and summary.

### Phase 3 - Test Armbian (hardware)
1. Run R3 baseline boot.
2. Run R4 GPU/Vulkan/LLM if boot passes.
3. Compare with R5.

### Phase 4 - Decide
1. Run R6 soak on the best candidate.
2. Publish decision: Armbian viable, viable with limits, or not viable for LLM.
3. Feed result into the `proj:alpha` hub /`proj:alpha` hub repo as a separate decision.

## Definition of done

- Every uncertain item has a report with status, evidence, date, and confidence.
- Vendor and Armbian LLM runs use the same model and prompt set.
- Final recommendation states: use for LLM, use for non-LLM OS, or do not use yet.

## Update 2026-12-10

- Phase 1 done (R1, R2). Phase 2 cancelled (owner: stay on Armbian). Phase 3 done (R3 boot/baseline, R4 GPU/Vulkan, plus CPU-set and dual-host tests). Phase 4 in progress: 10+5 min soak passed. Open: 30-60 min soak on the production service pattern, then the decision record.
- Gaps from above: boot report, artifact inventory, GPU matrix, LLM benchmarks, soak: all filled in `docs/runs/`. Only the vendor comparison remains open, cancelled by owner.
- Verdict so far: Armbian is viable for CPU LLM use. Qwen3-4B Q4_K_M at `15.09 t/s` decode on A720 cores. Vulkan and NPU are blocked upstream and tracked as low-p parity items.
