# R1 - Armbian artifact confirmation

- Date: 2026-11-29
- Status: open
- Uncertainty: U1, U2

## Question

Does Armbian publish an official Orange Pi 6 Plus image, and where is its build config?

## What we know

- `armbian/build` contains `config/sources/families/cix-p1.conf` and CIX 6.18/7.3 kernel assets.
- PR #9854 merged CIX P1 ACPI support and lists Orange Pi 6 Plus in issue #8363 scope.
- No `orangepi-6-plus` board config file was found in `config/boards` on `main` via GitHub API tree search.
- A web snippet suggested `armbian.com/boards/orangepi6-plus`, but direct fetch failed in this environment.

## Research steps

1. From a clean browser/network, open:
   - https://www.armbian.com/download/
   - https://www.armbian.com/boards/
   - https://www.armbian.com/boards/orangepi6-plus (if exists)
2. Record page URL, status, board name, maintainer, support level, image list, kernel, release date.
3. For each image, record: filename, URL, checksum, size, desktop/minimal, kernel branch.
4. Check Armbian mirror/release locations and `armbian/os` artifacts.
5. In `armbian/build`, search commits/PRs/tags for `orangepi 6 plus`, `orangepi-6-plus`, `opi6plus`.
6. If no board config exists, determine whether images come from a generic CIX/UEFI target or another naming scheme.

## Evidence to capture

- Screenshots or saved HTML/PDF of pages.
- Exact image URLs and SHA256.
- `gh` command output and links.

## Exit criteria

- Confirmed: official image exists, with artifact list and checksums.
- Or confirmed: no official image; document nearest supported CIX target.
