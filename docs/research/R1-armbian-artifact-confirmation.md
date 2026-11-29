# R1 - Armbian artifact confirmation

- Date: 2026-11-29
- Status: in progress
- Uncertainty: U1, U2

## Question

Does Armbian publish an official Orange Pi 6 Plus image, and where is its build config?

## Confirmed (2026-11-29)

- Armbian board page fetched with IPv4 and saved as evidence:
  - URL: https://www.armbian.com/boards/orangepi6-plus
  - Evidence: `docs/research/evidence/2026-11-29-armbian-orangepi6-plus-page.html`
  - Page title/description: "Orangepi 6 Plus | Armbian", "Community support, 8 images available including Forky, Resolute, Trixie."
- Image names visible in page payload:

| Image | Branch | Kernel | Type |
|---|---|---:|---|
| `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` | current | 6.18.65 | minimal |
| `Armbian_26.11.3_Cix-acpi_resolute_current_6.18.65_minimal.img.xz` | current | 6.18.65 | minimal |
| `Armbian_26.11.3_Cix-acpi_resolute_current_6.18.65_gnome_desktop.img.xz` | current | 6.18.65 | desktop gnome |
| `Armbian_26.11.3_Cix-acpi_resolute_current_6.18.65_kde-plasma_desktop.img.xz` | current | 6.18.65 | desktop kde |
| `Armbian_26.11.3_Cix-acpi_forky_edge_7.3.6_hyprland-crypt_desktop.img.xz` | edge | 7.3.6 | desktop hyprland |
| `Armbian_26.11.2_Cix-acpi_trixie_current_6.18.64-homeassistant.img.xz` | current | 6.18.64 | homeassistant |
| `Armbian_26.11.0-trunk.149_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` | current | 6.18.65 | minimal trunk |
| `Armbian_26.11.0-trunk.149_Cix-acpi_resolute_current_6.18.65_minimal.img.xz` | current | 6.18.65 | minimal trunk |

## Important observation

- Image names use `Cix-acpi`, not `orangepi6-plus`.
- `armbian/build` has `config/boards/cix-acpi.conf` (BOARD_NAME "Cix-ACPI", BOARDFAMILY `cix-p1`, maintainer `HeyMeco`).
- There is no `orangepi-6-plus.conf` board file on `main`. OPi6+ appears to be served by the generic CIX ACPI board target.

## Still missing

- Direct download URLs, SHA256 files, and signature/checksum verification.
- Board page status details (support level, known issues, maintainer notes) beyond metadata.
- Confirmation from Armbian download API/mirror index.

## Next steps

1. Extract full image asset links/checksums from Armbian download API or release assets.
2. Save URLs/checksums in `docs/research/evidence/2026-11-29-armbian-os-cix-assets.txt`.
3. Confirm whether CIX-ACPI image is the intended OPi6+ path in Armbian docs/forum.
