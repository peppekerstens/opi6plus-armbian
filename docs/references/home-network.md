# Reference: home network values

This repo never stores home-network specifics. It refers to them by ID. The authoritative values live in the private repo [`home-network`](https://github.com/peppekerstens/home-network), file `docs/network/wifi.md`, plus `inventory.md` for hosts.

## IDs used in this repo

| ID | Meaning | Resolves in |
|---|---|---|
| `net:home-ssid` | Main home WiFi SSID | home-network `docs/network/wifi.md` |
| `net:home-ext-ssid` | Extended SSID name seen during the rogue incident | home-network `docs/network/wifi.md` |
| `net:home-subnet` | Home LAN subnet and gateway | home-network `docs/network/overview.md` |
| `net:rogue-subnet` | Wrong subnet handed out by the rogue AP | home-network `docs/network/wifi.md` |
| `host:opi6plus` | The Orange Pi 6 Plus board IP | home-network `inventory.md` |
| `user` | Board login name | home-network `inventory.md` row for `opi6plus` |
| `ap:home-main` | BSSID of the AP the board should use | home-network `docs/network/wifi.md` |
| `ap:rogue-home-net` | BSSID of the rogue AP (excluded with `bssid_blacklist`) | home-network `docs/network/wifi.md` |
| `dev:wifi-dongle-opi6plus` | MAC of the USB WiFi adapter. The board's interface name derives from it. | home-network `docs/network/wifi.md` |
| `proj:alpha` | Private Alpha robot project hub repo | home-network `projects.md` |

## How to resolve a value

1. Open the home-network repo (private).
2. Read `docs/network/wifi.md` for SSIDs, BSSIDs, subnets, and the dongle MAC.
3. Read `inventory.md` and search `opi6plus` for the host address and login.

## Scope note

This repo documents the board, Armbian, and the tests. It does not document the network itself. The network facts, the rogue AP details, and the credentials belong to `home-network`.

## Rules

1. Never copy a value from home-network into this repo, its commits, or run logs.
2. When a run report needs an identifier, write the ID and, if needed, the fact that a value was observed.
3. The rogue-AP incident is described in the run report "Board operations". Its device values are only in home-network.
