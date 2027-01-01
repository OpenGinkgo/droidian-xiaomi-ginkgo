# Waydroid

Status: the package installs, the binder nodes exist and the Waydroid container starts **[device]**.
Switching Waydroid on in Settings reboots the whole phone about 50 seconds later **[device]**. The cause
is unknown. Evidence tags are explained in [README.md](README.md).

## What works

- The kernel now creates `anbox-binder`, `anbox-hwbinder` and `anbox-vndbinder` next to the three
  Android ones (`CONFIG_ANDROID_BINDER_DEVICES`, see `docs/kernel-config.md` in the kernel repository)
  and `/dev/anbox-*` link to `/dev/binderfs/anbox-*` **[device]**.
- `sudo dpkg --configure -a` finished without errors and a Waydroid page appeared in Phosh's Settings
  **[device]**.
- `waydroid.cfg` reads `vendor_type = HALIUM_11`, `binder = anbox-binder`, `vndbinder = anbox-vndbinder`,
  `hwbinder = anbox-hwbinder` **[device]**.

## What happens when it is switched on

From `/var/lib/waydroid/waydroid.log` **[device]**:

1. `lxc-start` runs at 13:52:07 and `lxc-info` reports `RUNNING`.
2. `[gbinder] Service manager /dev/anbox-hwbinder has appeared` and the sensors HAL is ready.
3. From 13:52:32 to 13:52:54 the session tool prints `Failed to get service waydroidplatform, trying
   again...` twice a second. That is the Android system inside the container still booting; a first
   boot is slow, so the waiting alone is not the fault.
4. The log ends there and the phone restarts. `/sys/fs/pstore` is empty afterwards, and there is no
   persistent journal (`Specifying boot ID or boot offset has no effect, no persistent journal was found`).

Messages that look alarming and are not the cause as far as the evidence goes:

| Message | Meaning |
| --- | --- |
| `cgroup2_devices.c ... Failed to load bpf program` | LXC tries a cgroup device filter in BPF. That program type does not exist in this 4.14 tree (`BPF_PROG_TYPE_CGROUP_DEVICE` is absent from `include/uapi/linux/bpf.h`) **[source]**. The container still reached `RUNNING` **[device]** |
| `open_without_symlink ... vibrator ... was a symbolic link` | Only the vibrator mount is skipped; the container still started **[device]** |
| `waydroid-sensors-daemon ERROR: Sensor humidity / temperature Not found` | The phone has no such sensors in `sensorfw` |

## Why a reboot leaves no trace

- The kernel has `CONFIG_PSTORE_RAM=y`, `CONFIG_PSTORE_CONSOLE=y` and a `ramoops` region in
  `ginkgo-trinket-memory.dtsi` **[source]**, and pstore records were read in earlier stages of the port.
- A panic would normally leave a `console-ramoops` file. The kernel also has
  `CONFIG_QCOM_FORCE_WDOG_BITE_ON_PANIC=y` **[source]**, which resets the SoC from the panic path; whether
  the record is written before that reset is not known.
- `systemd-pstore` may move the files out of `/sys/fs/pstore` at boot. Its archive is
  `/var/lib/systemd/pstore/`. Not checked yet **[hypothesis]**.
- A reset the kernel does not see (a power or hardware reset, or a CPU stuck with interrupts off that trips
  the watchdog) leaves nothing at all.

## A subsystem crash resets the whole phone by default

In `drivers/soc/qcom/subsystem_restart.c` every subsystem (modem, ADSP, wireless, video, ...) is created
with `kzalloc` and the driver never sets `restart_level`, so it starts at `RESET_SOC` (value 0, shown as
`SYSTEM`). With that level a crash of any of them ends in
`panic("subsys-restart: Resetting the SoC - %s crashed.")` **[source]**. Stock Android normally changes
the level to `RELATED` with a vendor script, which is an assumption about the vendor side **[hypothesis]**;
nothing shows that it runs inside the Droidian container.

If that is what happens, the reboot is a symptom and the real fault is a subsystem crashing while
Waydroid starts. The same mechanism could also explain the earlier Bluetooth freeze, because the
Bluetooth chip is driven by firmware on one of those subsystems. That link is a **[hypothesis]**.

## To find the cause

1. Stream the kernel log to the PC, so the last lines survive the reset:
   `ssh droidian@<ip> 'sudo dmesg -w' | tee waydroid-dmesg.txt`
2. Read the levels: `cat /sys/bus/msm_subsys/devices/subsys*/{name,restart_level}`.
3. Look for `Restart sequence requested for <name>` in the streamed log; it names the subsystem.
4. Check the pstore archive: `sudo ls -laR /var/lib/systemd/pstore/`.
5. Try `echo RELATED | sudo tee /sys/bus/msm_subsys/devices/subsys*/restart_level` and start Waydroid
   again. If the phone stays up, the log shows which subsystem restarted. This is an experiment, not a fix.
6. Plug in the charger and start from a full battery, to rule out a power dip.

## Open

- What resets the phone (subsystem, power, GPU, or something else).
- Which graphics path Waydroid picked: `cat /var/lib/waydroid/waydroid.prop` shows `ro.hardware.gralloc`
  and `ro.hardware.egl`.
- Networking, the images in `/usr/share/waydroid-extra/images`, and apps: untested until the container stays up.
