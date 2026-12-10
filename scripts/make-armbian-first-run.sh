#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: scripts/make-armbian-first-run.sh --ssid SSID --out FILE [options]

Create an Armbian first-run config (armbian_first_run.txt).
The script does not store secrets. Pass the WiFi password by env var or stdin.

Required:
  --ssid SSID         WiFi network name
  --out FILE          Output file path

Password (choose one for WiFi):
  --wifi-pass-env VAR Read WiFi password from environment variable VAR
  --wifi-pass-stdin   Read WiFi password from stdin (first line)

Options:
  --hostname NAME     Set hostname on first boot
  --user NAME         Create/keep this user name (Armbian default flow still applies)
  --disable-wifi      Disable WiFi block (Ethernet only)
  --no-delete         Do not delete the config after first run
  -h, --help          Show this help

Example:
  ARMBIAN_WIFI_PASSWORD='<secret>' \
    scripts/make-armbian-first-run.sh \
      --ssid 'MyNetwork' \
      --wifi-pass-env ARMBIAN_WIFI_PASSWORD \
      --out /media/$USER/armbi_boot/armbian_first_run.txt
USAGE
}

SSID=""
OUT=""
HOSTNAME=""
USER_NAME=""
WIFI_PASS_ENV=""
WIFI_PASS_STDIN=0
DISABLE_WIFI=0
NO_DELETE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ssid) SSID="${2:-}"; shift 2 ;;
    --out) OUT="${2:-}"; shift 2 ;;
    --hostname) HOSTNAME="${2:-}"; shift 2 ;;
    --user) USER_NAME="${2:-}"; shift 2 ;;
    --wifi-pass-env) WIFI_PASS_ENV="${2:-}"; shift 2 ;;
    --wifi-pass-stdin) WIFI_PASS_STDIN=1; shift ;;
    --disable-wifi) DISABLE_WIFI=1; shift ;;
    --no-delete) NO_DELETE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

[[ -n "$SSID" || "$DISABLE_WIFI" -eq 1 ]] || { echo "--ssid is required (or use --disable-wifi)" >&2; usage; exit 2; }
[[ -n "$OUT" ]] || { echo "--out is required" >&2; usage; exit 2; }

WIFI_KEY=""
if [[ "$DISABLE_WIFI" -eq 0 ]]; then
  if [[ -n "$WIFI_PASS_ENV" && "$WIFI_PASS_STDIN" -eq 1 ]]; then
    echo "Use only one of --wifi-pass-env or --wifi-pass-stdin" >&2
    exit 2
  fi
  if [[ -n "$WIFI_PASS_ENV" ]]; then
    WIFI_KEY="${!WIFI_PASS_ENV-}"
  elif [[ "$WIFI_PASS_STDIN" -eq 1 ]]; then
    IFS= read -r WIFI_KEY || true
  else
    echo "WiFi password required: use --wifi-pass-env or --wifi-pass-stdin (or --disable-wifi)" >&2
    exit 2
  fi
  [[ -n "$WIFI_KEY" ]] || { echo "WiFi password is empty" >&2; exit 2; }
fi

umask 077
tmp="$(mktemp "${OUT}.tmp.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

{
  echo "# Armbian first run configuration"
  echo "# Generated locally. Do not commit secrets."
  if [[ "$NO_DELETE" -eq 0 ]]; then
    echo "FR_general_delete_this_file_after_completion=1"
  else
    echo "FR_general_delete_this_file_after_completion=0"
  fi
  echo "FR_net_change_defaults=1"
  echo "FR_net_ethernet_enabled=1"
  if [[ "$DISABLE_WIFI" -eq 0 ]]; then
    echo "FR_net_wifi_enabled=1"
    printf "FR_net_wifi_ssid='%s'\n" "$SSID"
    printf "FR_net_wifi_key='%s'\n" "$WIFI_KEY"
  else
    echo "FR_net_wifi_enabled=0"
  fi
  echo "FR_general_sshd_regenerate_host_keys=1"
  if [[ -n "$HOSTNAME" ]]; then
    printf "FR_general_hostname='%s'\n" "$HOSTNAME"
  fi
  if [[ -n "$USER_NAME" ]]; then
    printf "FR_general_user='%s'\n" "$USER_NAME"
  fi
} > "$tmp"

mv "$tmp" "$OUT"
trap - EXIT
echo "Wrote $OUT"
