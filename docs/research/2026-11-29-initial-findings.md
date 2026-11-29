# Research report: initial Armbian/CIX findings

- Date: 2026-11-29
- Scope: Orange Pi 6 Plus (CIX P1 / CD8180 / Sky1) Armbian status
- Status: draft, evidence-based

## Confirmed evidence

| Item | Evidence | Confidence |
|---|---|---|
| CIX P1 Armbian family exists in `armbian/build` main | `config/sources/families/cix-p1.conf` exists. It uses ACPI/UEFI/GRUB. `current=6.18`, `edge=7.3`. The config mentions vendor 6.6 GPU/NPU/VPU DKMS and blobs. | High |
| Armbian merged CIX P1 ACPI support | PR [#9854](https://github.com/armbian/build/pull/9854) merged 2026-06-22, "Add cix-p1 support". It reports an MS-R1 test, NPU/VPU DKMS, Mali blob, and `aipu` blacklisted by default. | High |
| CIX P1 ACPI tracker includes Orange Pi 6 Plus | Issue [#8363](https://github.com/armbian/build/issues/8363) closed 2026-06-22. Scope included Radxa Orion O6, O6N, Orange Pi 6 Plus, Minisforum MS-R1. | High |
| CIX kernel patch/config assets exist | `config/kernel/linux-cix-p1-current.config`, `linux-cix-p1-edge.config`, and `patch/kernel/archive/cix-6.18/*`, `cix-7.3/*` exist in the tree. | High |
| No Orange Pi 6 Plus board config file found in `config/boards` on main | GitHub tree/API search did not return `orangepi-6-plus*.conf/csc/wip/eos`. A `radxa-orion*` name search also returned nothing. | Medium |
| Armbian board page claim remains unconfirmed in this environment | Web snippets claimed `armbian.com/boards/orangepi6-plus` and 8 images. A direct fetch failed in this environment. I did not confirm live page content. | Low |

## Earlier incorrect statement

On 2026-11-29, an earlier assessment said Armbian had no Orange Pi 6 Plus image or build support. That statement was too strong. The `cix-p1` family and merged PR #9854 show Armbian CIX P1 ACPI support. The open questions are OPi6+ image availability and hardware behavior.

## Practical reading

- Armbian CIX P1 base support exists.
- Primary artifacts in this session do not confirm Orange Pi 6 Plus image/support status.
- Hardware tests must confirm GPU, Vulkan, NPU, and LLM usability.

## Sources checked

- https://github.com/armbian/build/pull/9854
- https://github.com/armbian/build/issues/8363
- https://github.com/armbian/build/blob/main/config/sources/families/cix-p1.conf
- `gh api repos/armbian/build/git/trees/main?recursive=1`
- https://www.armbian.com/boards/orangepi6-plus (fetch failed in this environment)
