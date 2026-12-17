# Run: Armbian CPU-set and dual-host check (Orange Pi 6 Plus)

- Date: 2026-12-09 (artifacts timestamped 2026-12-10 UTC on board)
- Tester: owner (login via `docs/references/home-network.md`)
- Board: Orange Pi 6 Plus 16GB (CIX P1 / CD8180 / Sky1), the board user at `host:opi6plus` (IDs in `docs/references/home-network.md`), hostname `cix-acpi`
- OS: Armbian 26.11.7 trixie, kernel `6.18.67-current-cix-p1`, aarch64
- Build: llama.cpp `v1.1.1` (`1579b02`), `~/opi6plus-armbian/src/llama.cpp/build/bin/llama-bench`
- Mode: CPU only (`-ngl 0 -dev none`)

## Purpose

Measure which CPU core set is best for one llama.cpp host. Measure whether two split CPU hosts hit RAM bandwidth, thermal, or scheduling limits.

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
- A520 = logical CPUs 2-5. A720 = logical CPUs 0,1,6-11.
- A720 `cpuinfo_max_freq` is not uniform. The kernel exposes one cpufreq policy per CPU pair.
- 2026-12-17 addendum: `cpu_capacity` re-verified on the board. A720: cpu0,1 = 1024; cpu10,11 = 984; cpu6,7 = 905; cpu8,9 = 866. A520 (cpu2-5) = 279. Cores 0,1 are the strongest.

## Test 3 - CPU core-set comparison

Command pattern:

```sh
taskset -c <set> llama-bench -m <gguf> -p 512 -n 128 -r 2 -ngl 0 -dev none -t <n>
```

Models:
- `qwen2.5-coder-1.5b-instruct-q4_k_m.gguf` (1,117,320,768 bytes)
- `qwen3-0.6b-q4_k_m.gguf` (484,220,320 bytes)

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
- All 12 cores were slower than A720-only: pp512 -26% for Qwen2.5 and -32% for Qwen3.
- Qwen3 all-12 tg128 had high spread (51.36 +/- 5.43 t/s). Treat that value as noisy.
- A520-only was too slow for normal use.
- The earlier 8-thread run without `taskset` matched A720-only by luck. That run is not representative for core-set comparison.
- `llama-bench` can print "Vulkan" as the backend label even with `-ngl 0 -dev none`. The measured compute was CPU.

Artifacts (local): `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09-cpu-sets/`
- `summary.md`
- `qwen2.5-coder-1.5b/{a720-8t,a520-4t,all-12t}.txt`
- `qwen3-0.6b/{a720-8t,a520-4t,all-12t}.txt`

## Test 4 - Dual-host / RAM bottleneck / thermal check

Model: Qwen3-0.6B Q4_K_M. Args: `-p 512 -n 128 -r 2 -ngl 0 -dev none` (CPU only).

Isolated vs combined (two processes at the same time, split CPU sets):

| Case | CPU set | Threads | pp512 t/s | tg128 t/s |
|---|---|---:|---:|---:|
| A720 alone | 0,1,6-11 | 8 | 186.03 | 82.18 |
| A720 during combined | 0,1,6-11 | 8 | 186.09 | 80.81 |
| A520 alone | 2-5 | 4 | 15.10 | 14.23 |
| A520 during combined | 2-5 | 4 | 15.07 | 14.34 |

Efficiency and wall time:
- Sum of isolated vs combined: pp512 201.13 vs 201.16 t/s (100.0%).
- Sum of isolated vs combined: tg128 96.41 vs 95.15 t/s (98.7%).
- A520 alone: 122.38 s for `-r 2`. A520 during combined: 122.68 s (+0.24%).
- The A720 job (about 12 s) finished inside the A520 job.
- 3-round concurrent wall times: 122.63 s, 123.33 s, 123.55 s.

Memory bandwidth (`mbw`, MiB/s, one run per method, 1 GiB working set):

| Set | MEMCPY alone | MEMCPY concurrent | DUMB alone | DUMB concurrent | MCBLOCK alone | MCBLOCK concurrent |
|---|---:|---:|---:|---:|---:|---:|
| A720 | 13814 | 12597 | 14778 | 13285 | 28990 | 27708 |
| A520 | 6758 | 6088 | 8439 | 8405 | 8621 | 8629 |

Memory note:
- A720 MEMCPY dropped 8.8% during the pure-copy concurrent test.
- LLM decode used much less memory bandwidth than the mbw stress test. The LLM throughput loss was near zero.

Thermals and frequency:
- Highest observed zone: 58 C (TZB1). Idle class: about 36 C.
- Every A720 core reached `cpuinfo_max_freq` during the run.
- A520 stayed at 1800 MHz for the full 82 s sample.
- 800 MHz samples came from cores with no runnable thread, not from throttling.
- This test was short. A multi-minute run may behave differently.

`perf` / PMU:
- `perf` 6.12.121. No DDR or memory-controller PMU was present (`armv8_pmuv3_0/1` only).
- Cache misses did not increase in the combined window.
- A720: 2.92G cache misses alone vs 2.93G combined window; bus_access 8.88G vs 9.24G.
- A520: 16.55G cache misses alone and in combined window.
- A520 miss rate was 4.6x higher per access than A720. This explains the low A520 throughput better than DRAM saturation.

Conclusion:
- RAM was not the bottleneck in this test.
- Thermal throttling did not confound this test.
- Two split hosts (A720 + A520) gave near-full combined throughput.
- For one host, use A720-only. For two hosts, split by CPU set (A720 and A520) and keep each process pinned.

Limits:
- Short run. No long soak.
- One model for dual-host check (Qwen3-0.6B Q4_K_M).
- No direct DDR bandwidth counters.
- A larger model or a longer run can change the result.

Artifacts (local): `/tmp/opencode/opi6plus-results-2026-12-09/armbian-llm-2026-12-09-dualhost/qwen3-0.6b/`
- Key files: `summary.md`, `a720-alone.txt`, `a520-alone.txt`, `a720-concurrent-r1..r3.txt`, `a520-concurrent-r1..r3.txt`, `concurrent-wall.txt`, `ab-r1-*`, `ab-r2-*`, `mbw-isolated-1GiB.txt`, `mbw-conc-1GiB-*.txt`, `perf-*.txt`, `thermal-*.txt`, `cpufreq-*.txt`, `thermal-freq-timeline.csv`, `sustained-timeline.csv`, `meta.env`.

## Decision

- One host: use `taskset -c 0,1,6-11` with 8 threads.
- Two hosts on one board: use split sets (`0,1,6-11` and `2-5`).
- Do not use all 12 cores for one synchronized llama.cpp job.
- Repeat with a longer run and a larger model before production use.
