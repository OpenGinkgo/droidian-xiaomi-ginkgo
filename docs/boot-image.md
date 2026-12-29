# The boot image

`bootimage/build.sh` builds `boot.img` with `mkbootimg` from:

- `Image.gz` and `trinket.dtb` of one kernel release, plus that release's `dtbo.img`. The DTB and
  the dtbo are a matched pair: the bootloader returns to fastboot if they are mixed
  ([why](https://github.com/OpenGinkgo/halium-kernel-xiaomi-ginkgo/blob/main/docs/dtb-and-dtbo.md)) **[device]**.
- Droidian's `initrd.img-halium-generic` (package `linux-initramfs-halium-generic`).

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
| No `systempart=` | That one is for the Ubuntu Touch image, not for Droidian |

The command line must stay under about 500 characters (the bootloader cuts at about 511); the
script refuses to build otherwise.

## If it does not boot

1. Back in fastboot after a fraction of a second: the bootloader rejected the images. Check that
   `boot.img` and `dtbo.img` come from the same kernel release.
2. Stays on the Redmi logo: the kernel started. Use the pstore recipe from the Ubuntu Touch
   repository's `docs/testing-on-device.md`, and try adding `printk.devkmsg=on` to the command line.
3. Droidian's debugging notes for each boot stage:
   [docs.droidian.org/porting-guide](https://docs.droidian.org/porting-guide).
