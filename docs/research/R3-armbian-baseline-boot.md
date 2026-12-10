# R3 - Armbian baseline boot

- Date: 2026-11-29
- Status: done 2026-12-09. See `docs/runs/2026-12-09-armbian-baseline.md`.
- Uncertainty: U3

## Question

Does Armbian boot on Orange Pi 6 Plus and provide basic hardware support?

## Prerequisites

- R1 confirms an image or build artifact.
- SD/NVMe, power supply, serial console or HDMI, network.

## Test steps

1. Flash image and record checksum.
2. Boot with serial console attached.
3. Capture: `uname -a`, `cat /etc/os-release`, `dmesg -T`, `journalctl -b -p err`.
4. Check hardware: `lscpu`, `free -h`, `lsblk`, `ip a`, `lspci -nnk`, `lsusb`.
5. Check thermals/clocks: `sensors`, `cpupower frequency-info` or sysfs.
6. Record failures, workarounds, and boot time.

## Output

- `docs/runs/YYYY-MM-DD-armbian-baseline.md`
- Logs under a run directory, secrets removed.

## Exit criteria

- Pass: boots reliably, network/storage usable.
- Fail: no boot, missing critical driver, or unstable baseline.
