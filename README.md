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

## Armbian functional parity tracking (low priority)

Track these items as status notes only. This work has low priority because of other duties.

- Vulkan runtime stability on Panthor and panvk. Current state: the CPU path works. The Vulkan probe works. `llama.cpp` Vulkan fails at runtime with `vk::DeviceLostError` / DeviceLost.
- CIX NPU driver, runtime, and userspace path for LLM use. Current state: no proven `llama.cpp` NPU path exists. Armbian CIX config blacklists the AIPU driver by default. Stability and open issues remain. Keep the NPU out of the LLM gate.
- General driver and board-feature parity on Armbian CIX/Sky1.

Action: track upstream progress (Armbian, Mesa/panvk, CIX kernel/driver/userspace). Maybe contribute later, but only if time allows. No commitment and no schedule.
