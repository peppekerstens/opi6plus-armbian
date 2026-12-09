# Armbian OS CIX ACPI assets

- Date: 2026-11-29 (updated 2026-12-09)
- Status: current stable set confirmed. The selected image has a verified checksum.
- Sources: `https://www.armbian.com/orangepi-6-plus/`, `https://dl.armbian.com/cix-acpi/archive/`, `https://api.github.com/repos/armbian/os/releases`

## Current stable images (26.11.x, 2026-12-09)

These are the images on the live board page. The archive base is `https://dl.armbian.com/cix-acpi/archive/`.

| Asset | Branch | Kernel | Type |
|---|---|---|---:|
| `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` | current | 6.18.65 | minimal |
| `Armbian_26.11.3_Cix-acpi_resolute_current_6.18.65_minimal.img.xz` | current | 6.18.65 | minimal |
| `Armbian_26.11.3_Cix-acpi_resolute_current_6.18.65_gnome_desktop.img.xz` | current | 6.18.65 | gnome |
| `Armbian_26.11.3_Cix-acpi_resolute_current_6.18.65_kde-plasma_desktop.img.xz` | current | 6.18.65 | kde |
| `Armbian_26.11.3_Cix-acpi_forky_edge_7.3.6_hyprland-crypt_desktop.img.xz` | edge | 7.3.6 | hyprland |
| `Armbian_26.11.2_Cix-acpi_trixie_current_6.18.64-homeassistant.img.xz` | current | 6.18.64 | homeassistant |

The Home Assistant image is not in the archive scan. Take its URL from the board page.

### Selected image facts

| Field | Value |
|---|---|
| File | `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` |
| SHA256 | `89285435f423991060e19441619cc41d2a0e0c1ff6593e14c064ca54abea7e2a` |
| Compressed size | 436,410,228 bytes (416.2 MiB) |
| Uncompressed size | about 2,796 MiB (2.73 GiB) |
| Image URL | `https://dl.armbian.com/cix-acpi/archive/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` |
| SHA URL | same path plus `.sha` |
| Signature URL | same path plus `.asc` |

### Checksum and signature pattern

Each image has two sibling files at the same archive path:

- `<image>.img.xz.sha` holds one line: `<hash> <file name>`
- `<image>.img.xz.asc` holds the OpenPGP detached signature

The stable pointer form is `https://dl.armbian.com/orangepi6-plus/<name>`. Names are `Trixie_current_minimal`, `Resolute_current_minimal`, `Resolute_current_gnome`, `Resolute_current_kde-plasma`, `Forky_edge_hyprland-crypt`, and `Trixie_current_server-homeassistant`.

Each pointer name has four files: the image, `.sha`, `.asc`, and `.torrent`.

The pointer `.sha` returns the same hash as the archive `.sha` for the selected image. The folder `https://dl.armbian.com/orangepi6-plus/` returns HTTP 404 without a file name. The path `https://dl.armbian.com/cix-acpi/` lists only `archive/`.

## Historical pre-release images (26.8.0-trunk, captured 2026-11-29)

This set came from the `armbian/os` GitHub releases API. It is older than the current stable set. Keep it for trace only. The raw TSV capture is `2026-11-29-armbian-os-cix-assets.txt`.

URL pattern: `https://github.com/armbian/os/releases/download/<release>/<asset>`.

| Release | Size (bytes) | Asset |
|---|---:|---|
| 26.8.0-trunk.420 | 355072420 | `Armbian_26.8.0-trunk.420_Cix-acpi_forky_current_6.18.38_minimal.img.xz` |
| 26.8.0-trunk.420 | 991737196 | `Armbian_26.8.0-trunk.420_Cix-acpi_resolute_current_6.18.38_gnome_desktop.img.xz` |
| 26.8.0-trunk.400 | 354335764 | `Armbian_26.8.0-trunk.400_Cix-acpi_forky_current_6.18.38_minimal.img.xz` |
| 26.8.0-trunk.400 | 996288304 | `Armbian_26.8.0-trunk.400_Cix-acpi_resolute_current_6.18.38_gnome_desktop.img.xz` |
| 26.8.0-trunk.376 | 354059288 | `Armbian_26.8.0-trunk.376_Cix-acpi_forky_current_6.18.38_minimal.img.xz` |
| 26.8.0-trunk.376 | 996084440 | `Armbian_26.8.0-trunk.376_Cix-acpi_resolute_current_6.18.38_gnome_desktop.img.xz` |
| 26.8.0-trunk.326 | 353759436 | `Armbian_26.8.0-trunk.326_Cix-acpi_forky_current_6.18.38_minimal.img.xz` |
| 26.8.0-trunk.326 | 994314504 | `Armbian_26.8.0-trunk.326_Cix-acpi_resolute_current_6.18.38_gnome_desktop.img.xz` |

## Fetch and verify

```bash
IMG=Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz
BASE=https://dl.armbian.com/cix-acpi/archive
curl -fLO "$BASE/$IMG"
curl -fLO "$BASE/$IMG.sha"
curl -fLO "$BASE/$IMG.asc"
sha256sum -c "$IMG.sha"
gpg --verify "$IMG.asc" "$IMG"
```

## Notes

- The board page listed 8 images on 2026-11-29 and 6 images on 2026-12-09. The trunk images left the page.
- The board-page HTML capture is `2026-11-29-armbian-orangepi6-plus-page.html`.
- `scripts/fetch-armbian-cix-assets.py` still reads the `armbian/os` API. It does not list archive files. Use it only for the historical set.
- Fetch each `.sha` before flash for any image other than the selected one.
