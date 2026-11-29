# Status

Date: 2026-11-29

## Goal

Test Armbian on Orange Pi 6 Plus 16GB (CIX P1 / CD8180 / Sky1).

## Current findings

| Finding | Confidence | Evidence |
|---|---|---|
| Armbian CIX P1 family support exists in `armbian/build` | High | `config/sources/families/cix-p1.conf`, CIX kernel configs/patches |
| CIX P1 ACPI support merged | High | [armbian/build#9854](https://github.com/armbian/build/pull/9854), merged 2026-06-22 |
| Orange Pi 6 Plus included in CIX P1 ACPI tracker | High | [armbian/build#8363](https://github.com/armbian/build/issues/8363), closed 2026-06-22 |
| Official OPi6+ Armbian board image exists | Unconfirmed | Web snippets mention board page/images; direct fetch failed in this environment |
| GPU/Vulkan/LLM usable on Armbian OPi6+ | Unknown | No hardware run yet |

## Correction

An earlier note said Armbian OPi6+ support was not found. That was too strong. CIX P1 support exists in Armbian build; OPi6+ image/feature status remains unconfirmed.

## Next checks

1. Complete R1: confirm official image/artifact from a clean network.
2. Complete R2: trace board config/build path in `armbian/build`.
3. Run R5: capture vendor Debian/Ubuntu LLM baseline.
4. Run R3/R4: boot Armbian and test GPU/Vulkan/LLM.
5. Run R6: soak test before any deployment decision.

See `docs/research/` and `docs/plans/2026-11-29-forward-plan.md`.
