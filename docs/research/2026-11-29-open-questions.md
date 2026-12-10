# Research report: uncertain items and follow-up plans

- Date: 2026-11-29
- Status: resolved 2026-12-10 (U6 cancelled by owner, U8 partial and deferred)

## Uncertain items

| ID | Uncertainty | Why it matters | Confidence | Next evidence |
|---|---|---|---|---|
| U1 | Official Orange Pi 6 Plus Armbian board/image exists | This decides flash or build path | Low | Confirm live board/download page, image URLs, checksums, maintainer |
| U2 | Board config name/path for OPi6+ in Armbian build | This gives reproducible builds and issue reports | Medium | Search commits/PRs/tags; inspect build artifacts and board inventory |
| U3 | Boot and basic hardware on Armbian | This decides base viability | Low | Boot test: UART, display, Ethernet, USB, NVMe, power, thermals |
| U4 | GPU/Vulkan path on Armbian | LLM inference speed depends on it | Low | Check DRM/Panthor/mali_kbase, Vulkan ICD, `vulkaninfo`, llama.cpp Vulkan |
| U5 | NPU usability | NPU may give acceleration later, likely not for LLM now | Low | Check AIPU driver/device nodes, SDK status, blacklist reason |
| U6 | Vendor Debian/Ubuntu GPU userspace compatibility | This gives the first LLM baseline | Medium | Vendor image inventory, kernel, Mesa/Vulkan packages, blob requirements |
| U7 | LLM performance on OPi6+ | This drives the primary LLM host decision | Low | Run same model/prompt gate on vendor and Armbian |
| U8 | Thermal/power stability under LLM load | This affects robot reliability | Low | Sustained load test: temperature, throttling, PSU draw |

## Report plan per uncertainty

### R1 - Armbian artifact confirmation
- **Question**: Does Armbian publish OPi6+ images?
- **Method**: Check Armbian board/download pages from a clean network. Check `armbian/os`, mirrors, and announcements. Record URLs and checksums.
- **Output**: `docs/research/R1-armbian-artifact-confirmation.md`
- **Pass signal**: Primary download artifact, or an explicit "not available".
- **Owner action**: Use browser access or a machine outside the current IPv6 fetch issue.

### R2 - Build config trace
- **Question**: How does OPi6+ map into Armbian build?
- **Method**: Use `gh` to search commits/PRs/files for `orangepi 6 plus`, `opi6plus`, `cix`. Inspect family hooks and board config conventions.
- **Output**: `docs/research/R2-build-config-trace.md`
- **Pass signal**: Exact config path, or confirmed absence.

### R3 - Boot and baseline hardware
- **Question**: Can Armbian boot and provide basic I/O?
- **Method**: Flash image. Collect boot logs, `uname -a`, `lspci`, `lsusb`, `ip a`, `lsblk`, `dmesg`.
- **Output**: `docs/runs/YYYY-MM-DD-armbian-baseline.md`
- **Pass signal**: Boot to login. Network and storage work.

### R4 - GPU/Vulkan/LLM
- **Question**: Can Armbian run a local LLM with useful speed?
- **Method**: Identify GPU stack. Run `vulkaninfo`. Build llama.cpp. Benchmark CPU and Vulkan with the same model.
- **Output**: `docs/runs/YYYY-MM-DD-armbian-llm.md`
- **Pass signal**: Stable inference, measured tok/s, no GPU crash.

### R5 - Vendor baseline
- **Question**: What performance does vendor Debian/Ubuntu provide?
- **Method**: Run the same benchmark as R4 on the vendor image.
- **Output**: `docs/runs/YYYY-MM-DD-vendor-llm.md`
- **Pass signal**: Comparable metrics table.

### R6 - Thermal/power soak
- **Question**: Can the selected image/runtime sustain LLM load?
- **Method**: Run 30 to 60 minute inference loop. Sample temperature, frequency, RSS, MemAvailable, throttling, and `dmesg` errors.
- **Output**: `docs/runs/YYYY-MM-DD-soak.md`
- **Pass signal**: Stable run, no OOM, acceptable thermal behavior.

## Priority order

1. R1 artifact confirmation. It is cheap and blocks wrong assumptions.
2. R2 build config trace. It is cheap and repo-only.
3. R5 vendor baseline. It gives the first useful LLM number.
4. R3 Armbian baseline boot. Run it if R1 finds an artifact.
5. R4 Armbian GPU/LLM. It is the main decision.
6. R6 soak. Run it before robot deployment.

## Resolution (2026-12-10)

| ID | Answer | Evidence |
|---|---|---|
| U1 | Yes. `cix-acpi` board target publishes OPi6+ images. Selected: `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal` | `docs/research/R1-armbian-artifact-confirmation.md` |
| U2 | Yes. `config/boards/cix-acpi.conf`, family `cix-p1.conf` | `docs/research/R2-build-config-trace.md` |
| U3 | Boot passes. SSH, NVMe, USB WiFi work. Ethernet `NO-CARRIER` because no cable is connected (owner, not a driver gap). HDMI tested by owner (pass). Audio out of scope | `docs/runs/2026-12-09-armbian-baseline.md` |
| U4 | GPU probe passes (Mali-G720, panvk). Vulkan runtime fails: `DeviceLost`, driver hangs, and it slows CPU serving for large models. Use CPU-only builds | Run report, Tests 2 and 5 |
| U5 | NPU not usable for LLM. AIPU blacklisted in Armbian. Open driver issues. Out of gate | `docs/research/2026-11-29-npu-llama-path.md` |
| U6 | Cancelled. Owner stays on Armbian to avoid vendor lock-in | `docs/status.md` decision |
| U7 | Armbian numbers: Qwen3-0.6B 186/82, Qwen2.5-1.5B 124/37, Qwen3-4B 44/15 t/s (pp512/tg128, A720-only) | Run report, Tests 2-5 |
| U8 | Partial. 10+5 min soak stable, peak 64 C, no throttle. The board has no power sensor, so watts need an external PD meter or smart plug. 30-60 min run deferred | Run report, Test 5 |
