# R1 - Armbian artifact confirmation

- Date: 2026-11-29 (updated 2026-12-09)
- Status: done. Selected image booted and runs on hardware (see `docs/runs/2026-12-09-armbian-baseline.md`).
- Uncertainty: U1 (resolved), U2 (resolved)

## Question

Does Armbian publish an official Orange Pi 6 Plus image, and where is its build config?

## Answer

Yes. Armbian publishes Orange Pi 6 Plus images through the generic `Cix-acpi` board target. The board family is `cix-p1`. Select the Debian Trixie minimal current image for the first test.

## Selected image (2026-12-09)

| Field | Value |
|---|---|
| File name | `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` |
| Release | 26.11.3 |
| Branch | current |
| Kernel | 6.18.65 |
| Distribution | Debian Trixie, minimal |
| Download URL | https://dl.armbian.com/cix-acpi/archive/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz |
| SHA256 URL | https://dl.armbian.com/cix-acpi/archive/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz.sha |
| Signature URL | https://dl.armbian.com/cix-acpi/archive/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz.asc |
| SHA256 | `89285435f423991060e19441619cc41d2a0e0c1ff6593e14c064ca54abea7e2a` |
| Compressed size | 436,410,228 bytes (416.2 MiB) |
| Uncompressed size | about 2,796 MiB (2.73 GiB), per `xz -l` |
| Checksum state | Verified OK on 2026-12-09 |

The `.sha` file served from `dl.armbian.com` returns the same hash. The `.asc` file is an OpenPGP signature for the image. The mirror redirected to `https://fi.mirror.armbian.de/dl/cix-acpi/archive/` during the size check.

Stable pointer files also exist under `https://dl.armbian.com/orangepi6-plus/`:

- `Trixie_current_minimal` (image)
- `Trixie_current_minimal.sha`
- `Trixie_current_minimal.asc`
- `Trixie_current_minimal.torrent`

The pointer `.sha` file returns the same hash and the same file name. The folder `https://dl.armbian.com/orangepi6-plus/` returns HTTP 404 when requested without a file name.

## Board page facts (2026-12-09)

- URL: https://www.armbian.com/orangepi-6-plus/
- Title: "Orangepi 6 Plus | Armbian"
- Description: "Community support, 6 images available including Forky, Resolute, Trixie."
- Support level: Community support. No vendor or platinum support tier.
- Maintainer: Mecid (GitHub `HeyMeco`).
- Board family: `cix-p1`. Board target: `cix-acpi`.
- Latest stable on the page: 26.11.3, kernel 6.18.65.
- Older stable on the page: 26.11.2, kernel 6.18.64 (Home Assistant image).

The HTML capture at `docs/research/evidence/2026-11-29-armbian-orangepi6-plus-page.html` listed 8 image names. The live page on 2026-12-09 lists 6 images. The trunk images left the page. Treat the capture as historical and the live page as current.

## Image inventory reconciliation

Two artifact channels exist:

1. `dl.armbian.com` archive (current stable). This is the current board-page path. The file names use `Cix-acpi` and live under `cix-acpi/archive/`. The board page also uses `orangepi6-plus/<pointer>` for the latest image.
2. `github.com/armbian/os` releases (older pre-release channel). The capture on 2026-11-29 found `26.8.0-trunk.*` images for `Cix-acpi` with kernel 6.18.38 and `forky`/`resolute` releases. These are older than 26.11.3 and are not the selected image.

Reconciliation: both channels serve the same board family and the same `Cix-acpi` naming. The version moved from `26.8.0-trunk` on GitHub to `26.11.3` stable on `dl.armbian.com`. No conflict in board identity. See `docs/research/evidence/2026-11-29-armbian-os-cix-assets.md` for both sets with labels.

## Board config facts

- `config/boards/cix-acpi.conf` exists on `main`:
  - `BOARD_NAME="Cix-ACPI"`
  - `BOARD_VENDOR="cixtech"`
  - `BOARDFAMILY="cix-p1"`
  - `KERNEL_TARGET="current,edge"`
  - `KERNEL_TEST_TARGET="current"`
  - `FULL_DESKTOP="yes"`
  - `BOARD_MAINTAINER="HeyMeco"`
  - `INTRODUCED="2025"`
- There is no dedicated `orangepi-6-plus.conf` board file. A scan of 459 board files found only `cix-acpi.conf` for this target.
- Build trace is in `docs/research/R2-build-config-trace.md`.

## Remaining gaps

- Hardware boot is not confirmed. That belongs to R3.
- GPU, Vulkan, and LLM behavior are not confirmed. That belongs to R4.
- The OpenPGP signature is saved by URL but not verified against the Armbian keyring in this repo.

## Next steps

1. On hardware arrival, verify the saved SHA256 and the OpenPGP signature before flash.
2. Flash the selected image and record boot output in R3.
3. Record the exact boot firmware version and the ACPI table dump.
