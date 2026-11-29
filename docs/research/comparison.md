# Vendor vs Armbian comparison

- Date: 2026-11-29
- Status: pending hardware

## Test matrix

| Check | Vendor Debian/Ubuntu | Armbian CIX ACPI | Notes |
|---|---|---|---|
| Image/version | | | |
| Kernel | | | |
| Boot reliable | | | |
| Ethernet | | | |
| NVMe/USB | | | |
| GPU device present | | | |
| Vulkan works | | | |
| llama.cpp CPU build | | | |
| llama.cpp Vulkan build | | | |
| Prompt tok/s | | | |
| Generation tok/s | | | |
| TTFT | | | |
| Peak RSS | | | |
| Peak temp | | | |
| OOM/crash | | | |

## Decision rule

- Prefer vendor image if it is the only stable LLM path.
- Prefer Armbian if boot, GPU/Vulkan, and LLM metrics are stable and comparable.
- Keep both paths documented.
