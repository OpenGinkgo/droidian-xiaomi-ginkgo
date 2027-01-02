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

From `/var/lib/waydroid/waydroid.log` **[device]**: `lxc-start` runs, `lxc-info` reports `RUNNING`, the
`anbox-hwbinder` service manager appears, the sensors HAL is ready, and the session tool prints
`Failed to get service waydroidplatform, trying again...` twice a second while Android boots.

From a kernel log streamed to the PC over SSH during one run (`dmesg -w`, times in kernel seconds)
**[device]**:

| Time | Event |
| --- | --- |
| 1098.35 | `init: init first stage started!` (Android inside the container; the phone was charging at 28 %) |
| 1147.66 | `sys.boot_completed=1`: the Android system finished booting, about 49 s after it started |
| 1151.93 | `init: starting service 'vendor.camera-provider-2-4'`; it exits with status 1 at once (`failed to set task profiles`) |
| 1152.22 | `usercopy: kernel memory exposure attempt detected from 'anon_vma_chain' (98304 bytes)` |
| 1152.23 | `kernel BUG at mm/usercopy.c:72!` and `Internal error: Oops - BUG: 0 [#1] PREEMPT SMP` |
| 1152.24 | `Modules linked in:` is the last line; the stream ends there and the phone restarts |

So Android inside the container does boot; the `waydroidplatform` waiting is normal and the reboot comes
after it, not because of it.

## The kernel BUG

`CONFIG_HARDENED_USERCOPY=y` is set in the kernel **[source]**. Its check `report_usercopy()` in
`mm/usercopy.c` calls `BUG()` when a `copy_to_user` reads more bytes than the slab object it starts in holds
**[source]**. Here some code in the kernel copied 98304 bytes (96 KiB) to user space starting inside an
`anon_vma_chain` object, which is tiny. That is a bug in whichever driver passed a wrong pointer or length;
the check only stopped it from leaking memory.

What the log does **not** show: the function, the driver and the process. The stack trace is the next
lines after `Modules linked in:`, and they did not reach the PC. Nothing ties the BUG to the camera
provider; the provider failing just before it is a coincidence in time until the trace says otherwise
**[hypothesis]**.

Why the phone restarts and pstore was empty is also not shown. A reasonable reading is that the oops left
the kernel running (`panic_on_oops` is not known to be 1), the stuck task then hung the system and the
watchdog reset it, which writes no record **[hypothesis]**. The stock Android `init.rc` writes
`panic_on_oops 1` (the attempt inside the container failed: read-only `/proc/sys`) **[device]**.

## Things that are not the cause

| Message | Meaning |
| --- | --- |
| `cgroup2_devices.c ... Failed to load bpf program` | LXC tries a cgroup device filter in BPF. That program type does not exist in this 4.14 tree (`BPF_PROG_TYPE_CGROUP_DEVICE` is absent from `include/uapi/linux/bpf.h`) **[source]**. The container still reached `RUNNING` **[device]** |
| `open_without_symlink ... vibrator ... was a symbolic link` | Only the vibrator mount is skipped; the container still started **[device]** |
| `waydroid-sensors-daemon ERROR: Sensor humidity / temperature Not found` | The phone has no such sensors in `sensorfw` |
| `binder: ... ioctl 40046210 ... returned -22` (hundreds of lines) | `0x40046210` is the binder "oneway spam detection" ioctl, which this kernel's binder does not have (no `ONEWAY_SPAM` in `binder.h`) **[source]**; Android 13 userspace asks for it and carries on |
| `createProcessGroup ... Read-only file system`, `/dev/stune/top-app/tasks` missing | Android's cgroup setup inside the container; services still start |
| Flood of `LibBpfLoader` lines | Android loading its BPF programs; the tethering ones return `no error` |

## Subsystem restarts: ruled out for this run

`drivers/soc/qcom/subsystem_restart.c` starts every subsystem at `RESET_SOC`, which ends in
`panic("subsys-restart: Resetting the SoC ...")` **[source]**. That was the first suspect. The streamed
log has no `Restart sequence requested for ...` line and shows a `kernel BUG` instead, so it is not
what reset this phone **[device]**. The Bluetooth freeze may still be a different matter.

## To find the cause

The bug did not come back in later starts of the same phone, so it is intermittent or needs a cold start
**[device]**. Package `2027.01.02` sets `kernel.panic_on_oops=1` and a persistent journal so that the next
occurrence leaves a trace, see [crash-traces.md](crash-traces.md). The steps below still apply.

1. Check whether a record was archived: `sudo ls -laR /var/lib/systemd/pstore/` (`systemd-pstore` may
   move the files out of `/sys/fs/pstore` at boot) and `cat /proc/sys/kernel/panic_on_oops`.
2. Make the oops a panic so that the whole trace lands in pstore:
   `sudo sysctl -w kernel.panic_on_oops=1`, start Waydroid, and after the reboot read
   `/sys/fs/pstore/console-ramoops*` or the archive from step 1.
3. Keep streaming `dmesg -w` to the PC as well; the trace may reach it this time.
4. The trace gives the function and the process. Then read that driver's code for the 96 KiB copy.

## Open

- The driver that copies 96 KiB from a wrong pointer, and the process that asks for it.
- Which graphics path Waydroid picked: `cat /var/lib/waydroid/waydroid.prop` shows `ro.hardware.gralloc`
  and `ro.hardware.egl`.
- Networking, the images in `/usr/share/waydroid-extra/images`, and apps: untested until the container stays up.
