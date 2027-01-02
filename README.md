# droidian-xiaomi-ginkgo

[Droidian](https://droidian.org) (Debian + Phosh) for the **Xiaomi Redmi Note 8 (`ginkgo`, SM6125)**
and, in theory, the Redmi Note 8T (`willow`).

This repository is the **device adaptation**: Debian packages, the boot image recipe and the CI that
builds a flashable image. It sits on top of two other things:

| Piece | Where |
| --- | --- |
| Kernel, device tree pair and `dtbo.img` | [halium-kernel-xiaomi-ginkgo](https://github.com/OpenGinkgo/halium-kernel-xiaomi-ginkgo) releases |
| Droidian rootfs, `adaptation-hybris-api30-phone`, the Halium initramfs | Droidian's own archive and builder |
| Everything specific to this phone | this repository |

## History

This port **continues** [ubuntu-touch-xiaomi-ginkgo](https://github.com/Sysrchive/ubuntu-touch-xiaomi-ginkgo),
which is archived and discontinued. The Ubuntu Touch port booted to Lomiri with AppArmor on the
same kernel **[device]**; the kernel, the DTB/dtbo findings, the bootloader notes and the
`vndservicemanager` in this repository come from that work. The project moved to Droidian
because Debian and Phosh fit how we work, and to stop depending on Canonical's decisions.

## Status

**The port boots on the maintainer's `ginkgo`** and reaches Phosh. Wi-Fi, SMS, SIM detection, touch,
screen rotation and GPU acceleration work; the speaker plays; Bluetooth works with a headset; Waydroid runs; brightness and the torch are partial; the camera does not. The full
per-component list is in [CHECKLISTS.md](CHECKLISTS.md). Every claim in `docs/` carries an evidence tag (see
[docs/README.md](docs/README.md)).

## What is in here

| Path | What |
| --- | --- |
| `CHECKLISTS.md` | What works, what does not, what is untested (🟢🟡🔴❓) |
| `debian/` | Source package `adaptation-xiaomi-ginkgo` (three binary packages, version = date, e.g. `2026.12.29`) |
| `etc/`, `usr/`, `var/` | Files installed by `adaptation-ginkgo-configs` and `adaptation-ginkgo-android`, laid out like the real filesystem (the way Droidian's other adaptations do it) |
| `usr/lib/droid-system-overlay/` | Overlay for the Android container's `/system`: the init script that starts our `vndservicemanager` |
| `var/lib/droidian/phosh-notch/halium.json` | Notch and corner description so Phosh keeps the clock out from behind the camera ([docs/notch.md](docs/notch.md)) |
| `tools/vndservicemanager/` | Our own binder service manager: it needs no SELinux, so the kernel can run AppArmor only ([docs/vndservicemanager.md](docs/vndservicemanager.md)) |
| `bootimage/` | Builds `boot.img` and the `linux-bootimage-*` packages from a kernel release |
| `images/community_devices.yml` | Product definition for Droidian's rootfs builder |
| `.github/workflows/build.yml` | CI: packages, boot image, image |

## Packages

| Package | Contains |
| --- | --- |
| `adaptation-xiaomi-ginkgo` | Metapackage: pulls in everything below plus Droidian's generic Android 11 (`api30`) adaptation |
| `adaptation-ginkgo-configs` | udev rules, `phoc.ini`, notch JSON, GSettings overrides |
| `adaptation-ginkgo-android` | `vndservicemanager` binary and its init script, installed in `/usr/lib/droid-system-overlay/` |
| `linux-bootimage-xiaomi-ginkgo` | Built by `bootimage/build.sh`: `boot.img` and `dtbo.img` for `flash-bootimage` |

### Versioning

The version is the build date: `2026.12.29`. A second build on the same day is `2026.12.29.1`. CI
refuses any other format. Update `debian/changelog` (`dch -v 2026.12.30 "message"`) for each release.

## Requirements

- Redmi Note 8 with an unlocked bootloader and the **stock MIUI 12.5 (Android 11) firmware** installed
  first: the Android container uses its `vendor` partition, which is never modified.
- `fastboot` on the PC.

## Build and test

```bash
# Packages, natively on arm64 (or cross-building on amd64: add -a arm64 and install gcc-aarch64-linux-gnu)
sudo apt install debhelper devscripts build-essential
dpkg-buildpackage -us -uc -b            # runs the vndservicemanager tests, builds three .deb files
```

The full image is built by the workflow (**Actions, Run workflow**). More: [docs/build-pipeline.md](docs/build-pipeline.md).

## Flashing

The image is a zip with a `flash_all.sh`. **It erases userdata.** Read
[docs/flashing.md](docs/flashing.md) first, back up your boot and dtbo partitions, and keep a ROM
you can restore.

## Bugs and contact

Issues are disabled in the repositories on purpose. Report bugs in the
[OpenGinkgo BugTracker](https://github.com/OpenGinkgo/BugTracker). Contact: openginkgo@proton.me.

## License

Apache-2.0, see `LICENSE`. Two files taken from Droidian's `adaptation-droidian-miatoll` keep their
BSD-3-Clause license (`debian/copyright`).
