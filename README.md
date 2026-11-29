# opi6plus-armbian

Experiments and notes for running Armbian or Debian-based images on the Orange Pi 6 Plus (CIX P1 / CD8180 / Sky1).

## Scope

- Track CIX P1 / Sky1 support status.
- Build or test Armbian images when support becomes available.
- Document boot, kernel, GPU, NPU, and Vulkan findings.
- Keep board bring-up notes separate from product repos.

## Status

Initial research in progress. Armbian CIX P1 family support exists in `armbian/build`; Orange Pi 6 Plus image/feature status is not fully confirmed.

Read first:
- `docs/status.md`
- `docs/research/2026-11-29-initial-findings.md`
- `docs/research/2026-11-29-open-questions.md`
- `docs/plans/2026-11-29-forward-plan.md`

## Layout

- `docs/research/` - evidence reports and uncertain-item plans
- `docs/plans/` - forward plans and decision gates
- `docs/runs/` - hardware test runs from `TEMPLATE.md`

## Non-goals

- No Alpha product code.
- No secrets.
- No robot control code.
