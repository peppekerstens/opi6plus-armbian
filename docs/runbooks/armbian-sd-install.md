# Runbook: Armbian SD install and first run

## Purpose

Install the selected Armbian CIX ACPI image on Orange Pi 6 Plus, boot it on the network, and prepare SSH access.

## Selected image

| Field | Value |
|---|---|
| File | `Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` |
| Download URL | `https://dl.armbian.com/cix-acpi/archive/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz` |
| SHA256 | `89285435f423991060e19441619cc41d2a0e0c1ff6593e14c064ca54abea7e2a` |
| Board target | `cix-acpi` (CIX P1 / Orange Pi 6 Plus) |

## Safety

- Run `lsblk` before and after you insert the SD card. Confirm the device path.
- Replace `/dev/sdX` with the real SD device. Do not use a partition such as `/dev/sdX1`.
- Do not store WiFi or sudo passwords in this repo.

## 1. Download and verify

```sh
mkdir -p ~/Downloads/opi6plus-armbian
cd ~/Downloads/opi6plus-armbian
curl -L -O 'https://dl.armbian.com/cix-acpi/archive/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz'
curl -L -O 'https://dl.armbian.com/cix-acpi/archive/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz.sha'
sha256sum -c Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz.sha
```

Expected result: `OK`.

## 2. Flash the SD card

```sh
lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINTS
IMG="$HOME/Downloads/opi6plus-armbian/Armbian_26.11.3_Cix-acpi_trixie_current_6.18.65_minimal.img.xz"
DEV='/dev/sdX'   # replace
xzcat "$IMG" | sudo dd of="$DEV" bs=4M conv=fsync status=progress
sync
sudo partprobe "$DEV"
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINTS "$DEV"
```

## 3. Add first-run config (optional, for headless WiFi)

Mount the boot partition (`armbi_boot`) and create `armbian_first_run.txt`.

Use the helper script. Pass the WiFi password by environment variable or stdin. Do not put the password on the command line.

```sh
cd ~/github/opi6plus-armbian
read -r -s ARMBIAN_WIFI_PASSWORD
export ARMBIAN_WIFI_PASSWORD
./scripts/make-armbian-first-run.sh \
  --ssid '<SSID>' \
  --wifi-pass-env ARMBIAN_WIFI_PASSWORD \
  --out '/media/<user>/armbi_boot/armbian_first_run.txt'
unset ARMBIAN_WIFI_PASSWORD
sync
```

Generated fields:

- `FR_general_delete_this_file_after_completion=1`
- `FR_net_change_defaults=1`
- `FR_net_ethernet_enabled=1`
- `FR_net_wifi_enabled=1`
- `FR_net_wifi_ssid='<home-ssid>'`
- `FR_net_wifi_key='<PASSWORD>'` (value comes from env/stdin)
- `FR_general_sshd_regenerate_host_keys=1`

SSH is enabled by default on the minimal image.

## 4. Boot and find the board

1. Put the SD card in the board.
2. Connect power and network (Ethernet or the configured WiFi).
3. Find the board IP from the router/DHCP lease list, or scan the LAN.

```sh
# Example LAN scan (adjust subnet):
nmap -sn <home-subnet>  # subnet ID: docs/references/home-network.md
```

## 5. First SSH login

```sh
ssh <user>@<opi6plus-ip>
```

On first login, Armbian asks for the default password and then asks to set a new password. Keep the real password out of shell history and out of this repo.

## 6. Install the SSH key

```sh
ssh-copy-id -i ~/.ssh/id_ed25519.pub <user>@<opi6plus-ip>
```

Optional `~/.ssh/config` block on the workstation:

```sshconfig
Host opi6plus
  HostName <board-ip>
  User <user>   # from docs/references/home-network.md
  IdentityFile ~/.ssh/id_ed25519
  IdentitiesOnly yes
```

Then connect with:

```sh
ssh opi6plus
```

## 7. Baseline capture

Copy scripts to the board and run the baseline:

```sh
scp -r scripts bench <user>@<opi6plus-ip>:~/opi6plus-armbian/
ssh <user>@<opi6plus-ip> 'cd ~/opi6plus-armbian && bash scripts/collect-baseline.sh --out results/armbian-baseline && bash scripts/check-gpu-vulkan.sh results/armbian-gpu'
scp -r <user>@<opi6plus-ip>:~/opi6plus-armbian/results/armbian-baseline /tmp/opencode/opi6plus-results-$(date +%F)/
scp -r <user>@<opi6plus-ip>:~/opi6plus-armbian/results/armbian-gpu /tmp/opencode/opi6plus-results-$(date +%F)/
```

## Known first-run result (2026-12-09)

- Board reachable as the board user at `host:opi6plus` (IDs in `docs/references/home-network.md`)
- Hostname: `cix-acpi`
- OS: `Armbian 26.11.7 trixie`
- Kernel: `6.18.67-current-cix-p1`
- Baseline artifacts collected to `/tmp/opencode/opi6plus-results-2026-12-09` (30 files)

## Phase 2.3 (LLM bench, pending)

Do this after the baseline. Do not record performance numbers until the run finishes.

```sh
sudo apt update
sudo apt install -y vulkan-tools mesa-vulkan-drivers libvulkan-dev \
  cmake build-essential git curl wget python3 ca-certificates pkg-config

cd ~/opi6plus-armbian
bash scripts/install-llama-cpp.sh --dir "$HOME/src/llama.cpp" --vulkan

# Download the selected GGUF (Q4_K_M) to a local models directory.
mkdir -p ~/models
# Example (set the exact URL you trust):
# wget -O ~/models/qwen2.5-coder-1.5b-instruct-q4_k_m.gguf '<GGUF_URL>'

# Start server and run bench (record the exact commands and output).
# bash scripts/bench-llm.sh --llama-dir "$HOME/src/llama.cpp" --model ~/models/<model>.gguf --server http://127.0.0.1:8080/v1 --out results/armbian-llm-bench
```

Record: package versions, llama.cpp commit/tag, model file name + SHA256, full server command, bench output, and failures.
