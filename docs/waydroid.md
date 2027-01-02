# Waydroid

Status: works. The package installs, the binder nodes exist, the container starts and Android inside it
boots **[device]**. Switching Waydroid on restarted the whole phone twice, at the first Android boot after
its data was wiped **[device]**; the cause was a use after free in the kernel's `/proc/last_kmsg`, and with
that file turned off in the kernel config the same procedure (wipe the data, start Waydroid) completes
**[device]**. That is one clean run of the procedure, and the bug was intermittent before, so a restart in
later use would reopen this. Apps, networking and the camera inside Waydroid are untested. Evidence tags
are explained in [README.md](README.md).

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

`CONFIG_HARDENED_USERCOPY=y` stops a copy to user space that is larger than the slab object it starts in,
with `BUG()` **[source]**. With `kernel.panic_on_oops=1` (package `2027.01.02`) the oops became a panic and
the whole trace was kept **[device]**; the second run shows:

```
usercopy: kernel memory exposure attempt detected from 'kmalloc-128' (196075 bytes)
kernel BUG at mm/usercopy.c:72!
Process Thread-34 ... Comm: Thread-34
report_usercopy <- check_stack_object <- simple_read_from_buffer <- last_kmsg_read <- proc_reg_read <- vfs_read <- SyS_read
```

So a process in the Android container read `/proc/last_kmsg`, and the kernel copied 196075 bytes from a
pointer that now points into a 128-byte slab object. The first run stopped on the same check with
`'anon_vma_chain' (98304 bytes)`; that it is the same cause is a **[hypothesis]** (the pointer and the
size differ, as a stale pointer would).

The code (`fs/pstore/inode.c`) stores `console_buffer = record->buf` and frees `record->buf` when the
record file is removed, without clearing `console_buffer` **[source]**. `systemd-pstore` removes the
console record after archiving it at boot; the archive is in `/var/lib/systemd/pstore/` **[device]**. That is
a use after free reachable by any user (the file is world-readable). Android's `system_server` reads
`/proc/last_kmsg` when it builds its boot drop-box entries, which explains why Waydroid triggers it; that it
does so only at the first boot of an image is a **[hypothesis]**, it fits the bug not coming back on later
starts.

The fix is in the kernel repository: `CONFIG_PSTORE_LAST_KMSG` is turned off, see its
`docs/kernel-config.md`. The pstore files in `/sys/fs/pstore` stay. After the fix the first Android boot
with wiped data completed **[device]**.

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

## To test the fix

Done once on the phone **[device]**. To repeat it, after installing the kernel that has `CONFIG_PSTORE_LAST_KMSG` off:

1. `ls /proc/last_kmsg` must say that the file does not exist.
2. Wipe Waydroid's data so that Android boots as new: `sudo waydroid container stop`, then
   `sudo rm -rf /var/lib/waydroid/data` (a fresh directory is created on start), and start Waydroid.
3. The first boot has to complete. Keep `dmesg -w` streaming to the PC and the charger plugged in.

## Open

- More cold starts: the bug was intermittent, so a few more "wipe the data and start" cycles would settle it.
- Apps (WhatsApp), networking inside Waydroid, audio and the camera.
- Which graphics path Waydroid picked: `cat /var/lib/waydroid/waydroid.prop` shows `ro.hardware.gralloc`
  and `ro.hardware.egl`.
- Networking, the images in `/usr/share/waydroid-extra/images`, and apps: untested until the container stays up.
