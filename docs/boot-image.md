# The boot image

`bootimage/build.sh` builds `boot.img` with `mkbootimg` from:

- `Image.gz` and `trinket.dtb` of one kernel release, plus that release's `dtbo.img`. The DTB and
  the dtbo are a matched pair: the bootloader returns to fastboot if they are mixed
  ([why](https://github.com/OpenGinkgo/halium-kernel-xiaomi-ginkgo/blob/main/docs/dtb-and-dtbo.md)) **[device]**.
- Droidian's `initrd.img-halium-generic` (package `linux-initramfs-halium-generic`).

## First boot result: panic, `skip_initramfs` **[device]**

The first image went into a bootloop. The pstore log showed:

```
Kernel command line: ... droidian.lvm.prefer ... root=PARTUUID=a5a1014c-... skip_initramfs rootwait ro init=/init ...
Freeing initrd memory: 16452K
Kernel panic - not syncing: VFS: Unable to mount root fs on unknown-block(259,54)
```

The bootloader appends `skip_initramfs root=PARTUUID=<system> init=/init` itself. The kernel then
throws the ramdisk away and tries to use the `system` partition as root. The Ubuntu Touch image
relied on exactly that (its ext4 rootfs is flashed to `system`). Droidian needs its initramfs, so
the kernel got a new boot parameter, `ignore_skip_initramfs`
([patch](https://github.com/OpenGinkgo/halium-kernel-xiaomi-ginkgo/blob/main/docs/patches.md)),
and the command line here sets it. **The fix is untested**; it needs a kernel release built after the
patch (the workflow's default `continuous` tag).

## Second result: the initramfs runs, `run-init` finds no `/init` **[device]**

With `ignore_skip_initramfs` the phone no longer loops. The kernel runs Droidian's initramfs, which
finds the LVM volume group `droidian`, grows the root filesystem to the whole `userdata`, mounts
`android-rootfs.img` and then fails:

```
initrd: Found LVM VG droidian
EXT4-fs (dm-2): resized filesystem to 28056576
Begin: Running /scripts/init-bottom ...
run-init: opening console: No such device
Target filesystem doesn't have requested /init.
```

The initramfs stays in its rescue shell (USB network `192.168.2.15`, not the `10.15.19.82` of the
Ubuntu Touch image), which is why the PC sees the phone but there is no interface.

**Cause [device] + [source]:** the bootloader appends `init=/init` after our command line (it is
in the logged `Kernel command line`) and the initramfs passes that path to `run-init`. A Debian
root has no `/init`; systemd is at `/sbin/init`. We cannot put our own `init=` earlier: the last one wins.

**Change:** `adaptation-ginkgo-configs` ships the symlink `/init -> sbin/init` (`debian/adaptation-ginkgo-configs.links`). `dh_link` stores it as `/sbin/init`, which resolves inside the new root **[hypothesis]**.

## What was copied from the Ubuntu Touch image (it booted there **[device]**)

Header version 2, page size 4096, kernel/ramdisk/dtb offsets (`0x8000`, `0x02000000`,
`0x01f00000`), the `SEANDROIDENFORCE` tail and the command line.

## What is new and untested

| Item | Why it may matter |
| --- | --- |
| Droidian's initramfs instead of the UBports one | Different init scripts; it looks for the root filesystem in an LVM volume on `userdata` |
| `datapart=/dev/disk/by-partlabel/userdata` | `linux-android-google-sargo` passes `datapart=` with a block device; whether the by-partlabel path works in the initramfs is **[hypothesis]** |
| `droidian.lvm.prefer` | Taken from the sargo command line **[source]** |
| `apparmor=1 security=apparmor` | Worked on the Ubuntu Touch image; same kernel **[device]** |
| `ignore_skip_initramfs` | Needs the kernel patch, see above **[hypothesis]** |
| No `systempart=` | That one is for the Ubuntu Touch image, not for Droidian |

The script refuses a command line over 1000 characters (the header holds 512 + 1024; an Ubuntu
Touch image with a longer line than 512 booted **[device]**).

## If it does not boot

1. Back in fastboot after a fraction of a second: the bootloader rejected the images. Check that
   `boot.img` and `dtbo.img` come from the same kernel release.
2. Stays on the Redmi logo: the kernel started. Use the pstore recipe from the Ubuntu Touch
   repository's `docs/testing-on-device.md`, and try adding `printk.devkmsg=on` to the command line.
3. Droidian's debugging notes for each boot stage:
   [docs.droidian.org/porting-guide](https://docs.droidian.org/porting-guide).
