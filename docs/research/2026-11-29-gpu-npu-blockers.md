# GPU and NPU blockers (Orange Pi 6 Plus / CIX P1)

- Date: 2026-11-29
- Status: draft, evidence-based
- Scope: Armbian CIX ACPI path first; vendor image comparison second

## Summary

| Area | True blocker now | Not a blocker now | What to do before hardware |
|---|---|---|---|
| GPU display | No confirmed OPi6+ Armbian boot report | CIX P1 family support exists in Armbian build | Prepare boot/baseline scripts and evidence capture |
| GPU Vulkan/LLM | No measured Vulkan+llama.cpp result on OPi6+ Armbian; blob/userspace/driver match unknown | Vulkan packages and Mali firmware hooks exist in family config | Prepare CPU+Vulkan benchmark scripts; pin llama.cpp and model artifacts |
| NPU | No proven llama.cpp NPU path on CIX P1; AIPU driver blacklisted in Armbian family config | NPU DKMS package exists in Armbian flow | Treat NPU as experiment, not baseline; collect device/driver evidence only |

## GPU

### True blockers

1. **No hardware evidence.** No OPi6+ Armbian boot, no `dmesg`, no `/dev/dri`, no `vulkaninfo`, no llama.cpp run.
2. **Userspace/driver match risk.** Public CIX LLM Vulkan reports required specific kernel, userspace, and blob combinations. Armbian CIX ACPI may differ from vendor image.
3. **Performance unknown.** Vulkan can still fail the robot gate on speed, TTFT, thermals, or stability.

### Not true blockers

1. **No CIX support at all.** False. Armbian has `cix-p1` family, CIX kernel configs/patches, and CIX ACPI board target.
2. **No GPU packaging path.** False. `cix-p1.conf` installs `mesa-vulkan-drivers` from Debian Trixie backports when applicable and installs Mali firmware into initramfs.

### Evidence

- `config/sources/families/cix-p1.conf`: installs `mesa-vulkan-drivers` from Trixie backports; installs Mali firmware `arm/mali/arch12.8/mali_csffw.bin`; hooks initramfs.
- `config/sources/families/cix-p1.conf`: sets `INSTALL_HEADERS="yes" # Required for VPU/NPU DKMS`.
- Tao of Mac (2026-04-11) reported 8.4/9.7 tok/s for Qwen3.5 4B Q4_K_M on Vulkan. It required vendor kernel, userspace, and Vulkan patches.

### Work now

1. Keep vendor Debian/Ubuntu as first LLM baseline.
2. Use `scripts/check-gpu-vulkan.sh` and `scripts/bench-llm.sh` unchanged on both images.
3. Record exact kernel, Mesa/Vulkan packages, `/dev/dri/*`, `vulkaninfo --summary`, and llama.cpp commit.
4. If Vulkan fails on Armbian, capture logs and compare against vendor; do not port blindly.

### Port/test work after hardware

1. Boot Armbian CIX ACPI. Capture GPU modules, DRM nodes, Vulkan ICD, `vulkaninfo`.
2. Run llama.cpp CPU first. Then Vulkan. Same model/prompt set.
3. If Armbian Vulkan fails and vendor works, isolate kernel, Mesa, Mali/Panthor driver, firmware, and ACPI/DT deltas.
4. Only then consider port work in Mesa, kernel, or llama.cpp. Keep it as a separate experiment.

## NPU

### True blockers

1. **No LLM runtime path.** No confirmed llama.cpp/ggml backend runs target GGUF models on CIX P1 AIPU.
2. **Driver stability risk.** Armbian `cix-p1.conf` sets `MODULES_BLACKLIST="armchina_npu aipu" # NPU driver crashes on boot, blacklist for now`.
3. **Model/toolchain gap.** NPU inference needs model conversion, SDK, and operator support. GGUF is not a drop-in path.

### Not true blockers

1. **No NPU driver packaging at all.** False. Family config has NPU DKMS install path from `EvilOlaf/cix_opensource__npu_driver` releases.
2. **Need NPU for first value.** False. CPU/Vulkan is the baseline path.

### Work now

1. Mark NPU as out-of-scope for first LLM gate.
2. Add evidence checklist: presence of `/dev/aipu*`, module load state, `dmesg` errors, SDK availability.
3. Do not spend porting time before CPU/Vulkan baseline exists.

### Port/test work after hardware

1. Record stock Armbian NPU state with blacklist in place.
2. In a test image only, remove blacklist and test module load. Capture full `dmesg` and reboot behavior.
3. Evaluate only if a real inference runtime exists for CIX AIPU and target model format.
4. Do not block robot LLM decision on NPU.

## Detailed report

- NPU/llama.cpp path and issues: `docs/research/2026-11-29-npu-llama-path.md`

## Decision rule

- **Blocker for LLM baseline:** GPU/Vulkan unknown until measured.
- **Not blocker for project start:** NPU. Treat as optional experiment.
- **First acceptance path:** vendor image, CPU or Vulkan, measured benchmark.
- **Second path:** Armbian CIX ACPI, same benchmark, compare deltas.
