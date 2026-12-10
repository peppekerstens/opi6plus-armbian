# opi6plus-armbian

Experiments and notes for running Armbian on the Orange Pi 6 Plus (CIX P1 / CD8180 / Sky1). Primary purpose: small-brain host for the Alpha robot project (private hub repo, see `docs/references/home-network.md`).

## Scope

- Track CIX P1 / Sky1 support status.
- Build or test Armbian images when support becomes available.
- Document boot, kernel, GPU, NPU, and Vulkan findings.
- Keep board bring-up notes separate from product repos.

## Status

Hardware verified on one Orange Pi 6 Plus (16 GB). Armbian (`cix-acpi`) boots and serves CPU LLMs:
- Working path: llama.cpp CPU-only build, Qwen3-4B at `pp512 43.65` / `tg128 15.09` t/s on A720 cores. The 10+5 min soak is stable. Peak 64 C, no throttle.
- Blocked: Vulkan runtime (panvk `DeviceLost`, driver hangs). NPU (blacklisted, no llama.cpp path). Both are low-priority tracking items (see below).
- Vendor baseline: cancelled. The goal is Armbian with minimal vendor lock-in.

Last documentation pass: 2026-12-10.

Read first:
- `docs/status.md`
- `docs/research/2026-11-29-initial-findings.md`
- `docs/research/2026-11-29-open-questions.md`
- `docs/plans/2026-11-29-forward-plan.md`

## Layout

- `docs/research/` - evidence reports and uncertain-item plans
- `docs/plans/` - forward plans and decision gates
- `docs/runs/` - hardware test runs from `TEMPLATE.md`
- `docs/runbooks/` - step-by-step install and test procedures
- `docs/references/` - IDs for values that live in other repos. See `docs/references/home-network.md`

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
