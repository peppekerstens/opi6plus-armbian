# R2 - Build config trace

- Date: 2026-11-29
- Status: in progress
- Uncertainty: U2

## Question

How should Orange Pi 6 Plus be built or identified in Armbian build sources?

## Confirmed

- Generic board config exists: `config/boards/cix-acpi.conf`
  - `BOARD_NAME="Cix-ACPI"`
  - `BOARD_VENDOR="cixtech"`
  - `BOARDFAMILY="cix-p1"`
  - `KERNEL_TARGET="current,edge"`
  - `KERNEL_TEST_TARGET="current"`
  - `BOARD_MAINTAINER="HeyMeco"`
- Family config exists: `config/sources/families/cix-p1.conf`
  - ACPI/UEFI/GRUB, `LINUXFAMILY="cix-p1"`
  - `current=6.18`, `edge=7.3`
  - vendor 6.6 GPU/NPU/VPU DKMS/blobs mentioned
- Kernel config/patch assets exist:
  - `config/kernel/linux-cix-p1-current.config`
  - `config/kernel/linux-cix-p1-edge.config`
  - `patch/kernel/archive/cix-6.18/*`
  - `patch/kernel/archive/cix-7.3/*`
- PR [#9854](https://github.com/armbian/build/pull/9854) merged 2026-06-22 added cix-p1 ACPI support. Issue [#8363](https://github.com/armbian/build/issues/8363) listed Orange Pi 6 Plus in scope.

## Not found

- No `orangepi-6-plus.conf/csc/wip/eos` in `config/boards` on `main`.
- No `radxa-orion*` board config file found by name search.

## Working conclusion

- Orange Pi 6 Plus is likely targeted through the generic `Cix-ACPI` board build, not a dedicated OPi6+ board config.
- This must be confirmed by booting the CIX ACPI image on OPi6+ hardware and by checking Armbian board/download metadata.

## Next steps

1. Confirm build command in Armbian docs for CIX ACPI board.
2. Check whether any device-specific OPi6+ quirks exist in CIX family patches.
3. After hardware arrives, record boot behavior and device inventory in R3.
