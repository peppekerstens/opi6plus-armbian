# Status

Date: 2026-11-29

## Goal

Test Armbian on Orange Pi 6 Plus 16GB (CIX P1 / CD8180 / Sky1).

## Current findings

- Armbian board support for Orange Pi 6 Plus is not ready for first LLM/GPU use.
- `armbian/build` issue #8363 tracks CIX P1 ACPI support and mentions Orange Pi 6 Plus.
- CIX vendor BSP work exists, but userspace, GPU, NPU, and mainline integration are still moving parts.
- For LLM workloads, Vulkan/GPU path matters. Vendor Debian/Ubuntu is the safer first boot path in the product repo.

## Next checks

1. Watch Armbian CIX P1 issue and board page.
2. Record vendor image kernel, GPU driver, and Vulkan behavior.
3. Test Armbian only after a bootable image and GPU userspace path exist.