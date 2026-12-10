# Run: Armbian baseline (Orange Pi 6 Plus)

- Date: 2026-12-09
- Tester: owner (login via `docs/references/home-network.md`)
- Board: Orange Pi 6 Plus 16GB (CIX P1 / CD8180 / Sky1)
- Image/vendor/Armbian: Armbian minimal, Debian trixie, CIX ACPI current
- Image URL: https://dl.armbian.com/cix-acpi/archive/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz
- Checksum: SHA256 `89285435f423991060e19441619cc41d2a0e0c1ff6593e14c064ca54abea7e2a` (verified 2026-12-09)
- Kernel: `6.18.67-current-cix-p1` (observed on board)
- Boot media: SD, then NVMe root observed in baseline (`nvme0n1` Samsung MZALQ512HBLU-00BL2, 476.9G)
- Power supply: not recorded
- Cooling: not recorded

## Install and access

- Flash command pattern:
  ```sh
  xzcat "$IMG" | sudo dd of="$DEV" bs=4M conv=fsync status=progress
  sync
  sudo partprobe "$DEV"
  ```
- First-run config: `armbian_first_run.txt` on boot partition with `FR_general_delete_this_file_after_completion=1`, `FR_net_change_defaults=1`, `FR_net_ethernet_enabled=1`, `FR_net_wifi_enabled=1`, `FR_net_wifi_ssid='<home-ssid>'`, `FR_net_wifi_key='<PASSWORD>'`, `FR_general_sshd_regenerate_host_keys=1`. SSH enabled by default on minimal image.
- Helper script: `scripts/make-armbian-first-run.sh` (no secrets stored).
- SSH key install: `ssh-copy-id -i ~/.ssh/id_ed25519.pub board user at host:opi6plus (see `docs/references/home-network.md`)`
- Observed access: the board user at `host:opi6plus` (IDs in `docs/references/home-network.md`), hostname `cix-acpi`

## Commands

```sh
bash scripts/collect-baseline.sh --out results/armbian-baseline
bash scripts/check-gpu-vulkan.sh results/armbian-gpu
```

Artifacts copied to workstation: `/tmp/opencode/opi6plus-results-2026-12-09` (30 files, text only).

## Test 1 - Baseline collect (2026-12-09)

| Check | Result | Notes |
|---|---|---|
| Boot | pass | Board reachable over SSH after install. |
| Serial/HDMI console | HDMI pass | HDMI tested by owner. Audio: out of scope (owner). Serial not used. |
| Ethernet | not started | `enp97s0` and `enp49s0` present, both `NO-CARRIER`. Cause: no cable connected (owner, 2026-12-10). Not a driver gap. Retest when wired. |
| USB WiFi | pass | `wlan-usb` (ID `dev:wifi-dongle-opi6plus`) at `<opi6plus-ip>`. USB devices enumerated. |
| NVMe | pass | `nvme0n1` Samsung MZALQ512HBLU-00BL2 476.9G; root on `nvme0n1p2`. |
| Thermals idle | captured | Thermal zones captured in baseline artifacts. |
| GPU device | pass | `/dev/dri/renderD128` present; `card0`-`card5` present. |
| Vulkan/tooling probe | partial | `panthor` loaded. Mesa panfrost/lvp ICDs present. `vulkaninfo`/`glxinfo`/`clinfo` not installed at baseline time. |
| dmesg | blocked | `dmesg: read kernel buffer failed: Operation not permitted`. |
| Journal notes | captured | `journalctl-err.txt` records ACPI `CIXH2020`, `I2C0.UXC*`, `tpm_crb` fail, `rt5682s` mismatch, `ramoops` messages. |

Baseline facts:
- OS: Armbian 26.11.7 trixie (Debian 13)
- CPU: 12 cores (4x Cortex-A520 @ 1800 MHz, 8x Cortex-A720 with non-uniform max frequency; see CPU map below)
- RAM: 15 GiB, plus 7.7 GiB zram swap
- GPU stack at baseline: `panthor` loaded; no `vulkaninfo`/`glxinfo`/`clinfo` binaries
- Network: USB WiFi `wlan-usb` (ID `dev:wifi-dongle-opi6plus`) at `<opi6plus-ip>`
- Artifacts (local): `/tmp/opencode/opi6plus-results-2026-12-09/armbian-baseline` and `/tmp/opencode/opi6plus-results-2026-12-09/armbian-gpu`

## CPU map (verified)

Source: `/proc/cpuinfo` CPU part + cpufreq `cpuinfo_max_freq`.

| Logical CPU | CPU part | Cluster | cpuinfo_max_freq |
|---:|---|---|---:|
| 0 | 0xd81 | Cortex-A720 | 2600000 |
| 1 | 0xd81 | Cortex-A720 | 2600000 |
| 2 | 0xd80 | Cortex-A520 | 1800000 |
| 3 | 0xd80 | Cortex-A520 | 1800000 |
| 4 | 0xd80 | Cortex-A520 | 1800000 |
| 5 | 0xd80 | Cortex-A520 | 1800000 |
| 6 | 0xd81 | Cortex-A720 | 2300000 |
| 7 | 0xd81 | Cortex-A720 | 2300000 |
| 8 | 0xd81 | Cortex-A720 | 2200000 |
| 9 | 0xd81 | Cortex-A720 | 2200000 |
| 10 | 0xd81 | Cortex-A720 | 2500000 |
| 11 | 0xd81 | Cortex-A720 | 2500000 |

Notes:
- The A520 cluster is logical CPUs 2-5, not 0-3. The earlier assumption was wrong.
- The A720 max frequency is not uniform. The kernel exposes one cpufreq policy per CPU pair.

## Test 2 - Phase 2.3 Vulkan/toolchain + LLM bench (2026-12-09)

Packages installed:

```sh
sudo apt install -y vulkan-tools mesa-vulkan-drivers libvulkan-dev cmake \
  build-essential git curl wget python3 pkg-config pciutils glslc libshaderc-dev
```

Build:
- llama.cpp `v1.1.1`, commit `1579b02`
- CMake flags: `-DGGML_VULKAN=ON -DCMAKE_BUILD_TYPE=Release`
- Binaries: `llama-bench`, `llama-server`, `llama-cli`

Vulkan probe:
- `vulkaninfo`: pass
- Device: `Mali-G720 MC10` (panvk), Mesa 26.1.6
- llama.cpp saw the GPU

### Models (SHA256 verified against Hugging Face)

| Model | Quant | File | Bytes | SHA256 |
|---|---|---|---:|---|
| Qwen2.5-Coder-1.5B-Instruct | Q4_K_M | `qwen2.5-coder-1.5b-instruct-q4_k_m.gguf` | 1,117,320,768 | `cc324af070c2ecbfd324a30884d2f951a7ff756aba85cb811a6ec436933bb046` |
| Qwen3-0.6B | Q4_K_M | `qwen3-0.6b-q4_k_m.gguf` (HF name `Qwen_Qwen3-0.6B-Q4_K_M.gguf`) | 484,220,320 | `9acfc1e001311f34b4252001b626f2e466d592a42065f66571bff3790d4e1b14` |

Model notes:
- Qwen2.5 source: `https://huggingface.co/Qwen/Qwen2.5-Coder-1.5B-Instruct-GGUF`
- Official `Qwen/Qwen3-0.6B-GGUF` has Q8_0 only. Qwen3 Q4_K_M came from the bartowski mirror: `https://huggingface.co/bartowski/Qwen_Qwen3-0.6B-GGUF`
- Both SHA256 values match the Hugging Face LFS values (`sha-verify.txt`).

### Vulkan runtime result - fail

- `llama-bench -ngl 99 -p 512` aborted with `vk::DeviceLostError: ErrorDeviceLost` (`ggml-vulkan.cpp:355`, `waitForFences`).
- `llama-server` returned HTTP 500 on the first request and then exited.
- A tiny run (`-p 32 -n 16`) completed at about 3.2 t/s. That is about 11x slower than CPU, with no stability.
- The AMD/Intel-style retry knobs (`-fa off`, no coopmat) did not fix the failure.
- Conclusion: panvk reports "not a conformant Vulkan implementation, testing use only". The block is at the Mesa driver level, not at the llama.cpp build level.

### Vulkan instability follow-up: driver hang (2026-12-10)

The panvk failure is not only slow. It can hang the whole GPU driver.

- A second `llama-bench -ngl 99 -p 512` crash (`ErrorDeviceLost`) left `panthor` in a stuck reset loop.
- Kernel workers `panthor-csf-sched` (x3) and `panthor-reset-wq` entered `D` state (uninterruptible sleep). No kernel log entries marked the deadlock.
- After the hang, every llama.cpp tool that opens `/dev/dri/renderD128` was damaged, even with `-ngl 0`:
  - `llama-completion` and `llama-server` decoded at 0.32 t/s (47x slower than `llama-bench -dev none` at 15 t/s on the same binary and CPU set).
  - One `llama-completion --use-mmap mlock` run stuck in `D` state at `rpm_resume`. The process could not be killed.
- `llama-bench -dev none` (CPU) kept correct speed during the hang. CPU inference does not open the render node.
- Recovery: reboot. Killed processes do not clear the driver state.
- Operational rules learned:
  1. For CPU runs of `llama-bench` on the Vulkan build, always pass `-dev none`. `GGML_VK_DISABLE=1` does not help (verified 2026-12-10).
  2. Do not repeat `-ngl 99` Vulkan probes on a production board. Test on disposable media first.
  3. If inference tools run far below bench speed, check `ps -eo stat,comm | grep "^D"` for stuck `panthor` workers before debugging llama.cpp.
- The 2026-12-10 morning Qwen3-4B server/completion slowness (0.07-0.32 t/s) persisted after a reboot. Root cause is the Vulkan-enabled build plus this model size, not only the damaged driver state. The driver hang is a separate failure (see above).

### CPU results (initial run, 8 threads, no taskset)

This run was not pinned with `taskset`. It is non-representative for A720/A520 comparison. The scheduler likely chose A720 cores.

| Model | pp512 t/s | tg128 t/s | Prompt latency (5 prompts) |
|---|---:|---:|---|
| Qwen2.5-1.5B Q4_K_M | 123.55 | 36.67 | 0.16-1.52 s |
| Qwen3-0.6B Q4_K_M | 186.11 | 81.79 | 0.09-0.55 s |

Sanity check (5 short prompts, CPU; focus on tokens/s and reasonable short answers, not model-quality evaluation):
- Both models gave reasonable short answers.
- `17 * 23 = 391` was correct on both models.
- Name recall failed on both models (stateless run, expected).
- Qwen3 ran with thinking off (`--reasoning off`).

Thermals during bench: idle about 33-37 C, peak about 52 C (TZTR). No throttle observed.

Result paths (local):
- `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09/` (shared: vulkaninfo summary, build info, model provenance, sha verify, summary)
- `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09-qwen3-0.6b/` (Qwen3 run)
- Board copies also existed under `~/opi6plus-armbian/results/armbian-llm-2026-12-09*` at test time.

## Test 3 - CPU core-set comparison (2026-12-09, representative)

Full report: `docs/runs/2026-12-09-armbian-cpu-sets-dualhost.md`.

Command pattern:

```sh
taskset -c <set> llama-bench -m <gguf> -p 512 -n 128 -r 2 -ngl 0 -dev none -t <n>
```

Results (mean +/- sd, r=2):

| Model | Set | CPUs | Threads | pp512 t/s | tg128 t/s |
|---|---|---|---:|---:|---:|
| Qwen2.5-Coder-1.5B Q4_K_M | A720 only | 0,1,6-11 | 8 | 123.51 +/- 0.08 | 36.72 +/- 0.03 |
| Qwen2.5-Coder-1.5B Q4_K_M | A520 only | 2-5 | 4 | 11.68 +/- 0.00 | 6.34 +/- 0.00 |
| Qwen2.5-Coder-1.5B Q4_K_M | all cores | 0-11 | 12 | 91.18 +/- 0.90 | 25.82 +/- 0.20 |
| Qwen3-0.6B Q4_K_M | A720 only | 0,1,6-11 | 8 | 185.95 +/- 0.65 | 82.10 +/- 0.08 |
| Qwen3-0.6B Q4_K_M | A520 only | 2-5 | 4 | 15.03 +/- 0.01 | 14.37 +/- 0.02 |
| Qwen3-0.6B Q4_K_M | all cores | 0-11 | 12 | 125.67 +/- 0.61 | 51.36 +/- 5.43 |

Findings:
- A720-only (8 threads) was the best setting for one host.
- All 12 cores were slower than A720-only: pp512 -26% (Qwen2.5) and -32% (Qwen3). The A520 cores slowed the synchronized run.
- Qwen3 all-12 tg128 was noisy (51.36 +/- 5.43). Treat that number as noisy.
- A520-only was too slow for normal use.
- The initial no-taskset 8-thread run matched A720-only by luck.
- `llama-bench` can label the backend "Vulkan" even with `-ngl 0 -dev none`. The compute was CPU (numbers match the CPU-only run).

Artifacts (local): `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09-cpu-sets/`

## Test 4 - Dual-host / RAM bottleneck / thermal check (2026-12-09)

Full report: `docs/runs/2026-12-09-armbian-cpu-sets-dualhost.md`.

Model: Qwen3-0.6B Q4_K_M, CPU only, `-p 512 -n 128`.

Isolated vs combined (two processes at the same time, split CPU sets):

| Case | CPU set | Threads | pp512 t/s | tg128 t/s |
|---|---|---:|---:|---:|
| A720 alone | 0,1,6-11 | 8 | 186.03 | 82.18 |
| A720 during combined | 0,1,6-11 | 8 | 186.09 | 80.81 |
| A520 alone | 2-5 | 4 | 15.10 | 14.23 |
| A520 during combined | 2-5 | 4 | 15.07 | 14.34 |

Efficiency:
- Sum of isolated vs combined: pp512 201.13 vs 201.16 t/s (100.0%). tg128 96.41 vs 95.15 t/s (98.7%).
- A520 wall time alone 122.38 s vs combined 122.68 s (+0.24%). The A720 job (about 12 s) finished inside the A520 job.

mbw memory bandwidth (1 GiB, MiB/s, one run per method):

| Set | MEMCPY alone | MEMCPY concurrent | MCBLOCK alone |
|---|---:|---:|---:|
| A720 | 13814 | 12597 | 28990 |
| A520 | 6758 | 6088 | 8621 |

Thermals and frequency:
- Highest zone reached 58 C during the test window (idle 36 C class).
- Every A720 core reached `cpuinfo_max_freq` during the run. A520 stayed at 1800 MHz for the full 82 s sample.
- 800 MHz samples came from cores with no runnable thread, not from throttling.
- No DDR PMU was present. `perf` showed no cache-miss increase in the combined window (A720 2.92G misses alone vs 2.93G combined window; A520 16.55G in both). A520 miss rate was 4.6x higher than A720.

Conclusion:
- RAM bandwidth was not the bottleneck in this test.
- Thermal throttling did not confound this test.
- Two split hosts (A720 + A520) gave near-full combined throughput.
- Limits: short run. A longer run or a larger model may show thermal or memory limits.

Artifacts (local): `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09-dualhost/qwen3-0.6b/`

## Raw artifacts

- Workstation copy: `/tmp/opencode/opi6plus-results-2026-12-09/armbian-baseline` (14 files)
- Workstation copy: `/tmp/opencode/opi6plus-results-2026-12-09/armbian-gpu` (16 files)
- Workstation copy: `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09` (Phase 2.3 shared)
- Workstation copy: `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09-qwen3-0.6b/` (Phase 2.3 Qwen3)
- Workstation copy: `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09-cpu-sets` (Test 3)
- Workstation copy: `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09-dualhost/qwen3-0.6b` (Test 4)
- Key baseline files: `meta.env`, `os-release.txt`, `lscpu.txt`, `free.txt`, `lsblk.txt`, `ip.txt`, `journalctl-err.txt`, `dmesg.txt`, `modules.txt`, `drm-ls.txt`, `icd.txt`

## Test 5 - Qwen3-4B verify and soak (2026-12-10)

Model: `Qwen_Qwen3-4B-Instruct-2507-Q4_K_M.gguf` (2.32 GiB, 4.02B params, Q4_K_M). A720-only (`taskset -c 0,1,6-11`, `-t 8`). After a board reboot.

Bench verification:
- `llama-bench -ngl 0 -dev none`: `pp512 43.65`, `tg128 15.09` t/s. Peak RSS 5.14 GB.

Soak (`llama-bench -p 256 -n 128 -r 1` loop):
- 10 min: 27 iterations. `pp256 51.12-51.24`, `tg128 15.04-15.09` t/s. Zero drift.
- 5 min (right after): 14 iterations. `pp256 51.10-51.20`, `tg128 15.06-15.09` t/s.
- Thermals (sampled every 5 s): peak 64 C (TZB1). A720 cores at max frequency whenever scheduled. No throttling. 800 MHz samples are the 2 s gaps between passes.

Root cause of the server slowdown (the 47x gap):
- A llama.cpp build **with Vulkan compiled in** runs `llama-server`/`llama-cli`/`llama-completion` at 0.32 t/s decode for Qwen3-4B, even with `-ngl 0`. The main thread blocks in `drm_syncobj_array_wait_timeout` (GPU fence wait). `GGML_VK_DISABLE=1` does not prevent it on this build. The Dec-09 server runs for Qwen2.5-1.5B and Qwen3-0.6B were fast on the same build, so the effect is model/size dependent. Treat any Vulkan-enabled build as unsafe for serving.
- A CPU-only build (`cmake -B build-cpu -DGGML_VULKAN=OFF`) fixes it: server prompt eval `44.01 t/s`, decode `15.10 t/s`, 2.7 s for a 35-token answer. Matches `llama-bench`.
- Rule: serve from the CPU-only build. Do not use the Vulkan build for CPU serving.

Sanity (5 short prompts, server): answers reasonable, but run through the slow Vulkan-build server. `17*23` answered `401` (wrong). Rerun result below.

CPU-only server check: one prompt (35-token answer) in 2.7 s: prompt eval `44.01 t/s`, decode `15.10 t/s`. Matches `llama-bench`. The 47x gap is fully explained by the Vulkan-initialized build.

Sanity rerun (CPU-only build, clean): latencies 0.33-2.72 s (vs 26-138 s on the poisoned Vulkan-build server). 4/5 answers reasonable. `17*23` is answered `401` again. That is now a model finding, not a board or stack finding.

Artifacts: board `~/opi6plus-armbian/results/armbian-llm-2026-12-10-verify/`. Workstation copy: `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-10-verify/`.

## Board operations (2026-12-10)

- The board was rebooted to clear a hung `panthor` driver (D-state workers after a Vulkan `DeviceLost` abort).
- After the reboot the board joined a wrong access point that also broadcasts the home SSID (ID `net:home-ssid`, BSSID ID `ap:rogue-home-net`), also seen broadcasting `net:home-ext-ssid`). It got a lease on the rogue subnet (ID `net:rogue-subnet`) from the rogue gateway.
- Fix: `bssid_blacklist` set to the rogue BSSID (ID `ap:rogue-home-net`) in the wpa network block. Persistent via `/etc/wpa_supplicant/netplan-wlan-usb.conf` plus a systemd drop-in on `netplan-wpa-wlan-usb.service` (the netplan-generated file is replaced at unit start).
- Netplan bug noted: netplan 1.1.2-7 writes `ssid=P"<home-ssid>"` in the generated wpa config (invalid quoting). The drop-in masks it. Re-check after distro upgrades.
- SSH key login works for the board user at `host:opi6plus` (IDs in `docs/references/home-network.md`). `~/.ssh/config` on the workstation has a host entry (see `docs/runbooks/armbian-sd-install.md`).

## Conclusion

- Status: partial pass
- Confidence: high for install, boot, baseline facts, CPU map, CPU bench, CPU-set comparison, dual-host check, Qwen3-4B soak, and the Vulkan failures. Vendor comparison is cancelled by owner.
- Decision: use the CPU path for now. Serve from a **CPU-only build** (`-DGGML_VULKAN=OFF`); the Vulkan build crawls at 0.32 t/s in server mode. For one host, pin to A720 cores (`taskset -c 0,1,6-11`, 8 threads). Do not use all 12 cores for one synchronized llama.cpp job. Keep the Vulkan build only for a later panvk retest. Do not block work on Vulkan.
- Next action: run the vendor baseline (R5) and fill the vendor column in `docs/research/comparison.md`. Retest Vulkan after a Mesa panvk update. Repeat the dual-host test on a longer run or larger model before production use.
