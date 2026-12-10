# R2 - Build config trace

- Date: 2026-11-29 (updated 2026-12-09)
- Status: done. Config and command trace confirmed by the running board (`cix-acpi`, kernel `6.18.67-current-cix-p1`).
- Uncertainty: U2 (resolved)

## Question

How should Orange Pi 6 Plus be built or identified in Armbian build sources?

## Answer

Build with the generic `cix-acpi` board target. Use the `cix-p1` family. There is no dedicated Orange Pi 6 Plus board file.

## Build command (from Armbian docs)

The Armbian build docs moved to `https://docs.armbian.com/build-framework/getting-started/`. The docs give this CLI form:

```bash
./compile.sh build \
  BOARD=cix-acpi \
  BRANCH=current \
  RELEASE=trixie \
  BUILD_MINIMAL=yes \
  BUILD_DESKTOP=no \
  KERNEL_CONFIGURE=no
```

- `BOARD` is the board config base name, so `config/boards/cix-acpi.conf` gives `BOARD=cix-acpi`.
- `BRANCH=current` selects kernel 6.18. `BRANCH=edge` selects kernel 7.3.
- The first run needs `./compile.sh requirements`. The build runs inside Docker by default.
- The interactive path is `./compile.sh`.

The docs example uses `BOARD=uefi-x86`. The same switch layout applies to `cix-acpi`. This command is derived from the docs and the board file, not from a board-specific example in the docs.

## Confirmed config (2026-12-09)

- `config/boards/cix-acpi.conf`
  - `BOARD_NAME="Cix-ACPI"`
  - `BOARD_VENDOR="cixtech"`
  - `BOARDFAMILY="cix-p1"`
  - `KERNEL_TARGET="current,edge"`
  - `KERNEL_TEST_TARGET="current"`
  - `FULL_DESKTOP="yes"`
  - `BOARD_MAINTAINER="HeyMeco"`
  - `INTRODUCED="2025"`
- `config/sources/families/cix-p1.conf`
  - `LINUXFAMILY="cix-p1"`, `ARCH="arm64"`
  - ACPI, UEFI, GRUB boot path. `BOOTCONFIG="none"`.
  - `SERIALCON="ttyAMA0"` (SoC debug UART, SBSA).
  - `INSTALL_ARMBIAN_FIRMWARE=no`.
  - `INSTALL_HEADERS="yes"` (needed for VPU/NPU DKMS).
  - `current` uses kernel 6.18. `edge` uses kernel 7.3.
  - `KERNELPATCHDIR="archive/cix-${KERNEL_MAJOR_MINOR}"`.
  - The family hook installs `mesa-vulkan-drivers` from backports on Debian Trixie.
- Kernel assets exist:
  - `config/kernel/linux-cix-p1-current.config`
  - `config/kernel/linux-cix-p1-edge.config`
  - `patch/kernel/archive/cix-6.18/*`
  - `patch/kernel/archive/cix-7.3/*`
- PR [#9854](https://github.com/armbian/build/pull/9854) merged 2026-06-22 added cix-p1 ACPI support. Issue [#8363](https://github.com/armbian/build/issues/8363) listed Orange Pi 6 Plus in scope.

## Board inventory check

- `config/boards` on `main` holds 459 files.
- Name match for `orangepi6`, `opi6`, or `cix` returns only `cix-acpi.conf`.
- No `orangepi-6-plus.conf` exists.

## CIX family patches that touch Orange Pi 6 Plus

The patch set carries one OPi-named patch and several device-class patches. The OPi-named patch is the clearest OPi6+ quirk:

| Patch | Effect | Branches |
|---|---|---|
| `0072-fix-opi-str-usb-timeout.patch` | Fix xHCI timeout after resume from suspend-to-RAM (STR). Moves the platform-suspend clear before the power-lost check in `cdnsp_controller_resume()`. Author: Jianfeng Liu, CIX. | current 6.18, edge 7.3 |
| `4024-soc-cix-mark-the-Sky1-GPU-as-not-DMA-coherent-under-ACPI.patch` | Mark the Sky1 GPU as not DMA coherent under ACPI. | current, edge |
| `4025-drm-panthor-report-no-coherency-to-userspace-on-Sky1.patch` | Report no coherency to userspace. Affects the Panthor GPU path. | edge |
| `0038-gpu-panthor-fix-suspend-resume-for-sky1.patch` | Fix Panthor suspend/resume on Sky1. | current |
| `4011-PCI-sky1-write-the-ECAM-high-address.patch` | Fix PCIe ECAM high address. | current |
| `4016-PCI-sky1-cix-fix-AER-interrupt-storms.patch` | Fix AER interrupt storms. | current, edge |
| `4022-PCI-sky1-shut-the-firmware-s-NVMe-down-at-the-ACPI-scan.patch` | Shut down firmware NVMe at ACPI scan. | current, edge |
| `4026-serial-amba-pl011-keep-ACPI-SBSA-UART-names-stable.patch` | Keep the SBSA UART name stable. | current, edge |

The patch names use `opi` and `sky1`. The OPi patch body does not name the board model. Treat it as an OPi-family STR fix, not as proof of OPi6+ testing.

## Working conclusion

- Orange Pi 6 Plus is built through the generic `Cix-ACPI` board target with family `cix-p1`.
- Use `BOARD=cix-acpi BRANCH=current RELEASE=trixie BUILD_MINIMAL=yes` for the first build.

## Remaining gaps

- No board-specific OPi6+ config exists. Device behavior still depends on ACPI tables from the board firmware.
- Build success on this host is not tested. The prebuilt image is the first path.

## Next steps

1. After hardware arrives, record boot behavior and device inventory in R3.
2. If a custom build is needed, run the command above and keep the build log.
