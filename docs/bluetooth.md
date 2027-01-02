# Bluetooth

Status: adapter, scan, pairing, connecting a headset and music through it work **[device]**. Switching
Bluetooth off and on froze the whole system before package `2027.01.01` was installed **[device]**; in the
test after installing it, it did not freeze **[device]**. That is one test, so the cause of the earlier freeze
is still unknown. Calls over a headset and the headset's media buttons are untested. Evidence tags are explained in
[README.md](README.md).

## The kernel side

On Droidian `bluebinder` bridges the Android Bluetooth HAL (running in the container) to BlueZ through
`/dev/vhci`. The stock kernel config does not build the virtual HCI driver, so the service failed in a
loop with `Failed to open /dev/vhci device` (error 19) and no adapter existed **[device]**. The kernel
repository now builds `CONFIG_BT_HCIVHCI=y` (plus RFCOMM, BNEP and HIDP), see its `docs/kernel-config.md`.
With that kernel `/dev/vhci` exists, `bluetoothctl list` shows the controller and a headset pairs **[device]**.

## The first start after boot fails

The first `bluebinder` start after every boot stays in `activating (start)` for about a minute and then
the restart succeeds instantly **[device]** (`activating` since 17:42:03, `active` since 17:43:09 in the
status output). The log of one such boot shows `Bluetooth binder service failed`, then
`Remote has died, trying to reconnect...`, then a start timeout, which is consistent with that minute.
Why the HAL dies on the first attempt is not known; "the chip is not ready yet" is a **[hypothesis]**. Android's
log inside the container (`logcat`) around that time has not been read.

Switching Bluetooth on or off in Phosh during that minute is suspected to have frozen the whole
system once. That link is a **[hypothesis]**: the freeze was not reproduced later, and after the
restart, four off/on cycles in a row worked **[device]**. No `pstore` record exists for the freeze.

## The change

`usr/lib/systemd/system/bluebinder.service.d/10-ginkgo.conf` sets `TimeoutStartSec=20` and
`RestartSec=2`, so the restart that works comes after about 20 seconds instead of more than a minute.
It does not remove the first failure. A test made while the package was **not** installed (the speaker-name
file shipped in the same package was missing on the phone) still froze the system **[device]**. After the
package was installed, the same test did not freeze it **[device]**. Whether the drop-in is what fixed it
is a **[hypothesis]**: one run cannot separate it from luck, and the freeze was never reproduced on purpose.

Not done on purpose: a fixed `sleep` before the start. Nothing shows that the failure is a matter of
seconds, so a sleep would only hide it.

## Telling what froze, if it comes back

Not known: does SSH still answer when it freezes? If the screen is frozen but SSH works, Phosh or the
compositor hung and `journalctl -b -u phosh` and `dmesg` are readable; if SSH dies too, it is the kernel or
the hardware. `journalctl -kf` over SSH during the test shows the last lines before a kernel hang.

## To test

1. Reboot and run `systemctl status bluebinder` at once; with the drop-in `active` should come after about
   20 seconds, not a minute.
2. Switch Bluetooth off and on in Phosh during those seconds and afterwards.
3. Connect a headset after a fresh boot and play music.

## Open

- Why the first start fails (read `logcat` in the container after boot).
- `hfp_ag SDP record: Function not implemented` and `AVRCP: failed to init uinput` in the `bluetoothd` log:
  calls over a headset and the headset's play/pause buttons are untested and probably affected.
- `Failed to reset Adv Monitors: Unknown Command` at start: probably the 4.14 kernel lacking a feature;
  harmless so far **[hypothesis]**.
