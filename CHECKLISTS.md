# Hardware and software checklist

Status of every component on the Xiaomi Redmi Note 8 (`ginkgo` / `willow`) with Droidian.

| Symbol | Meaning |
| --- | --- |
| 🟢 | Working |
| 🟡 | Partial (works with limits, see the notes) |
| 🔴 | Not working |
| ❓ | Not tested |

All rows are **[device]** reports from the maintainer's own phone (`ginkgo`, MIUI 12.5 vendor)
unless the notes say otherwise. Last update: 2026-12-31. See [docs/open-issues.md](docs/open-issues.md)
for causes and next steps. Found something different on your phone? Report it at the
[BugTracker](https://github.com/OpenGinkgo/BugTracker).

## Boot and system

| Component | Status | Notes |
| --- | --- | --- |
| Boot (kernel, initramfs, LVM rootfs) | 🟢 | Needs the `ignore_skip_initramfs` kernel patch, the `/init` symlink and the GENI console, see [docs/boot-image.md](docs/boot-image.md) |
| Phosh (shell) | 🟢 | |
| Touchscreen | 🟢 | |
| Display output | 🟢 | |
| Screen rotation | 🟢 | |
| Notch / status bar layout | 🟢 | See [docs/notch.md](docs/notch.md) |
| Brightness control | 🟡 | Works, but still buggy |
| GPU acceleration | 🟢 | |
| USB networking (rndis / SSH) | ❓ | The rescue shell answered on rndis; the booted system was not checked |
| USB MTP / file transfer | ❓ | |
| Deep sleep / suspend | ❓ | Suspend is disabled by `10_disable-suspend.gschema.override`, not tested without it |
| Battery level and charging | ❓ | |
| Power button, volume keys | ❓ | |
| Vibration / haptics | ❓ | |
| Reboot / power off | ❓ | |
| Time / RTC | ❓ | |

## Connectivity

| Component | Status | Notes |
| --- | --- | --- |
| Wi-Fi | 🟢 | |
| Bluetooth | 🟢 | Adapter, scan, pairing, connecting and headset audio work; switching it off and on did not freeze the system in the latest test. Calls over a headset and its media buttons are untested |
| GPS / GNSS | ❓ | |
| NFC | ❓ | `nqx` probe warning in the kernel log (non-fatal on Ubuntu Touch) |
| Mobile data | ❓ | |
| Hotspot | ❓ | |

## Telephony

| Component | Status | Notes |
| --- | --- | --- |
| SIM detection | 🟢 | |
| SMS | 🟢 | |
| Voice calls (incoming and outgoing) | ❓ | |
| In-call audio | ❓ | Needs the `primary output` stream, see [docs/audio.md](docs/audio.md) |
| Dual SIM | ❓ | |
| USSD | ❓ | |

## Audio

| Component | Status | Notes |
| --- | --- | --- |
| Speaker | 🟢 | Needs the `deep_buffer` fix and shows up as "Internal Speaker", see [docs/audio.md](docs/audio.md) |
| Headphone jack | ❓ | |
| Microphone | ❓ | |
| Earpiece | ❓ | |
| Audio routing (call, media) | ❓ | |
| Bluetooth audio (A2DP) | 🟢 | Music plays through a connected headset |

## Camera

| Component | Status | Notes |
| --- | --- | --- |
| Rear camera(s) | 🔴 | |
| Front camera | 🔴 | |
| Flash / torch | 🟡 | Usually does not work. When it does, it is slow to turn on and then very hard to turn off; only a reboot switches it off |
| Video recording | 🔴 | Depends on the camera |

## Sensors and input

| Component | Status | Notes |
| --- | --- | --- |
| Accelerometer | 🟢 | Screen rotation works |
| Proximity sensor | ❓ | |
| Ambient light sensor | ❓ | |
| Gyroscope | ❓ | |
| Magnetometer / compass | ❓ | |
| Fingerprint reader | ❓ | Goodix (`goodix_fp` node exists in `/dev`) |
| Notification LED | ❓ | |

## Storage and system services

| Component | Status | Notes |
| --- | --- | --- |
| Internal storage (LVM on `userdata`) | 🟢 | The rootfs lives in the `droidian` volume group |
| microSD card | ❓ | |
| Android container (LXC) | ❓ | The system image is mounted; services inside were not checked |
| Waydroid | 🟢 | Installs, starts and Android boots, including the first boot after wiping its data. Needs the kernel with `/proc/last_kmsg` off, see [docs/waydroid.md](docs/waydroid.md). Apps, networking and the camera inside it are untested |
| `vndservicemanager` | ❓ | Shipped, not checked on Droidian, see [docs/vndservicemanager.md](docs/vndservicemanager.md) |
| Encryption | ❓ | |
| Updates via apt | ❓ | |

## Ports and variants

| Item | Status | Notes |
| --- | --- | --- |
| `ginkgo` | 🟢 | The phone the port is developed on |
| `willow` (Redmi Note 8T) | ❓ | Accepted by the flash script, never tested |

## How to update this file

One row per component, with the symbol, and a note for anything partial or broken. Change a symbol
only after testing on a device, and say which device in the pull request.
