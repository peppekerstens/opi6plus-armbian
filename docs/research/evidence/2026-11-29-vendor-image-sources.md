# Vendor image sources (Orange Pi 6 Plus)

- Date: 2026-11-29 (updated 2026-12-09)
- Status: done for artifact identification. File size is still unknown.
- Board RAM sizes: 16GB, 32GB, and 64GB. The vendor filenames carry no RAM size. Treat one image as the shared image for all three sizes.

## Official sources

| Source | URL | What it gives | Confidence |
|---|---|---|---|
| Orange Pi 6 Plus product page | http://www.orangepi.org/html/hardWare/computerAndMicrocontrollers/details/Orange-Pi-6-Plus.html | Specs. Lists 16GB/32GB/64GB LPDDR5 and Debian, Ubuntu, Android, Windows, ROS2 support. | High |
| Orange Pi 6 Plus support page | http://www.orangepi.org/html/hardWare/computerAndMicrocontrollers/service-and-support/Orange-Pi-6-Plus.html | Download entry point. Links the Google Drive folders. | High |
| Google Drive: Ubuntu images | https://drive.google.com/drive/folders/14vrKI_sFjvkravyDRIKskRYVMDfJB2kK | Ubuntu Noble image and `.sha` | High |
| Google Drive: Debian images | https://drive.google.com/drive/folders/1q-4S-qsTK6c_CjVw3VaCtL3gnrXzQIv9 | Debian Bookworm images and `.sha` | High |
| Google Drive: Android images | https://drive.google.com/drive/folders/1EGJKdZ1V4Vool18J6SyG0NVudSerBD7A | Android 14 image | High |
| Google Drive: Orange Pi OS (OH) | https://drive.google.com/drive/folders/1jrgZeoYCjDAeRD_4uIC0PWPGO8njqxu9 | OpenHarmony image | High |

The support page also links GitHub `https://github.com/orangepi-xunlong/orangepi-build` for source and build scripts.

## Vendor image facts (v1.0.2)

All files are in the Google Drive folders above. Each image has a sibling `.sha` file.

| OS | Kernel | File | SHA256 |
|---|---:|---|---|
| Debian Bookworm, GNOME desktop | 6.6.89 | `Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.6.89.img.xz` | `73c0abbbcfeab7204ced2d989f9ccc0850660ea4b308fe193dcf826be5e12d28` |
| Debian Bookworm, GNOME desktop | 6.1.44 | `Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.img.xz` | `be497c2515139fca24e9b878a35d3263357a5b2e8645a9f713bde575d2a84579` |
| Ubuntu Noble, GNOME desktop | 6.6.89 | `Orangepi6plus_1.0.2_ubuntu_noble_desktop_gnome_linux6.6.89.img.xz` | `b2a8d177dbbf0f145279bd73dea0d33aa5afafa3e9b3e328cbb2583704d93a94` |

Checksum form in the vendor `.sha` file: `<hash> *<file name>`.

### Direct download IDs

Google Drive file IDs from the folder listing:

| File | Drive file ID |
|---|---|
| `Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.6.89.img.xz` | `1zNjHqXprCpIIuIAPFG-SsMnumXdVzmbp` |
| `Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.6.89.img.xz.sha` | `1PLsFm5ww2q2njdWYNXpz4nhE0T4Aioug` |
| `Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.img.xz` | `1JnXVqG-4kbtDVirCrXWXIQSAxgJie7SB` |
| `Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.img.xz.sha` | `1ePdf-BaKMBzU181uJ8jW9R_bpyYceYZ1` |
| `Orangepi6plus_1.0.2_ubuntu_noble_desktop_gnome_linux6.6.89.img.xz` | `1yb-UrVGuEpkkQfJtbjYHUFgn7DV4qF85` |
| `Orangepi6plus_1.0.2_ubuntu_noble_desktop_gnome_linux6.6.89.img.xz.sha` | `19q1RR4YFtD9cZZ27ZdUlc_SORQWgzm4E` |

Download form: `https://drive.google.com/uc?export=download&id=<file id>`.

## Recommendation

- Use `Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.6.89.img.xz` as the first vendor baseline. It has the newer 6.6.89 kernel and the Debian package base.
- Keep `Orangepi6plus_1.0.2_ubuntu_noble_desktop_gnome_linux6.6.89.img.xz` as the second option.
- Both are desktop images. No minimal vendor image is listed.

## Known gaps and blockers

- File size is unknown. Google Drive returns an HTML page for a HEAD request, not a content length. Record the size after download.
- The support page uses several Drive folders. The folder titles in the HTML do not always match the label. Match the file name to the target, not the folder title.
- No checksum is published outside the Google Drive `.sha` file. Compare the downloaded file against that file.
- No release notes page was found for 1.0.2. Kernel version comes from the file name.

## Verify after download

```bash
FILE=Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.6.89.img.xz
sha256sum "$FILE"
# Compare with: 73c0abbbcfeab7204ced2d989f9ccc0850660ea4b308fe193dcf826be5e12d28
xz -l "$FILE"
```

## Current decision

- Do not guess the vendor image. The facts above come from the official support page and the linked Drive folders.
- Record the exact downloaded file and its checksum in the vendor run log before flash.
- Keep the vendor baseline as the first hardware LLM test.
