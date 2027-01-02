# Open issues

| Item | Status |
| --- | --- |
| First boot of the image | The kernel panic is fixed **[device]** (see [boot-image.md](boot-image.md)). The initramfs now mounts the root but `run-init` finds no `/init`; fixed with a symlink in the adaptation package, not yet re-tested |
| Droidian initramfs with our `datapart=` / LVM command line | **[hypothesis]**, see [boot-image.md](boot-image.md) |
| CI steps `bootimage` and `image` | Never run, see [build-pipeline.md](build-pipeline.md) |
| `vndservicemanager` in the Droidian container overlay | Path assumed, see [vndservicemanager.md](vndservicemanager.md) |
| Notch file accepted by Phosh | Untested, see [notch.md](notch.md) |
| udev rules | Taken from the miatoll adaptation; not compared with ginkgo's device nodes |
| `ofono` / modem | `ofono-binder-plugin` is pulled in; nothing configured for this modem |
| Audio | The speaker works with the `deep_buffer` fix and is named "Internal Speaker" **[device]** (see [audio.md](audio.md)). The `primary output` stream, microphone, headphone jack and calls are untested |
| Bluetooth | `bluebinder` failed because `/dev/vhci` did not exist; with the virtual HCI driver in the kernel the adapter appears, scans, pairs and connects a headset, and audio plays through it **[device]**. The whole-system freeze when switching it off and on was seen before the `bluebinder` drop-in was installed and did not happen in the test after it **[device]**; one test is not proof, so it stays open to reports. Open: why the first `bluebinder` start fails, calls and media buttons over a headset; see [bluetooth.md](bluetooth.md) |
| Waydroid | Installs, binder nodes, container and Android boot work **[device]**. Switching it on restarted the phone at the first Android boot: a use after free in the kernel's `/proc/last_kmsg` (`usercopy` BUG in `last_kmsg_read`) **[device]**. The kernel config now turns `CONFIG_PSTORE_LAST_KMSG` off; untested on the phone; see [waydroid.md](waydroid.md) |
| Camera | Not working; not investigated on Droidian yet |
| Torch | Usually does not work; when it does it is slow to turn on and very hard to turn off, only a reboot switches it off **[device]**. Not investigated |
| Suspend | Disabled by `10_disable-suspend.gschema.override` for now (no suspend entry in the power HAL on the Ubuntu Touch port) |
| `willow` (Redmi Note 8T) | Not covered: other panel, other notch |
| Single source for `vndservicemanager` | Copied from the Ubuntu Touch repository |
