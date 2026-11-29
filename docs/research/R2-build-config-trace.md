# R2 - Build config trace

- Date: 2026-11-29
- Status: open
- Uncertainty: U2

## Question

How should Orange Pi 6 Plus be built or identified in Armbian build sources?

## What we know

- `config/sources/families/cix-p1.conf` exists and defines current/edge kernels.
- CIX kernel configs and patches exist under `config/kernel` and `patch/kernel/archive`.
- No obvious `orangepi-6-plus` board file in `config/boards` on `main`.

## Research steps

1. Search code and history:
   - `gh search code --repo armbian/build 'orangepi 6 plus'`
   - `gh api repos/armbian/build/commits --jq ...` with path filters
   - Check `config/boards`, `config/sources/families`, `config/desktop`, `config/optional`
2. Inspect CIX family expectations: required board vars, UEFI/ACPI, bootloader, firmware hooks.
3. Compare with other CIX boards if present (Radxa Orion O6/O6N, Minisforum MS-R1).
4. Determine build command and artifact naming.

## Evidence to capture

- File paths, commit SHAs, PR links.
- Minimal board config draft if missing.

## Exit criteria

- Document exact build path, or document missing board config and required fields.
