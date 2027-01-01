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
| Audio | The speaker works with the `deep_buffer` fix **[device]** (see [audio.md](audio.md)). The `primary output` stream, microphone, headphone jack and calls are untested |
| Bluetooth | `bluebinder` failed because `/dev/vhci` did not exist; with the virtual HCI driver in the kernel the adapter appears, scans, pairs and connects a headset **[device]**. Audio plays through the headset **[device]**. Open: a system freeze when switching Bluetooth off and on (not reproduced, no pstore record) and a first `bluebinder` start that hangs for a minute before the restart works; see [bluetooth.md](bluetooth.md) |
| Camera | Not working; not investigated on Droidian yet |
| Suspend | Disabled by `10_disable-suspend.gschema.override` for now (no suspend entry in the power HAL on the Ubuntu Touch port) |
| `willow` (Redmi Note 8T) | Not covered: other panel, other notch |
| Single source for `vndservicemanager` | Copied from the Ubuntu Touch repository |
