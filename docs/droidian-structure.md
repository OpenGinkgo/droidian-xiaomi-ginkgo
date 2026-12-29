# How Droidian adaptations are laid out

Read on 2026-12-29 from the public repositories of Droidian: `adaptation-droidian-miatoll` (Xiaomi,
Android 10 vendor), `adaptation-google-sargo`, `linux-android-google-sargo`,
`linux-packaging-snippets`, `rootfs-templates`, `droidian` (the image builder) and
`android-image-flashing-template`. **[source]** for everything below.

## An adaptation package

- The source tree mirrors the target filesystem (`etc/`, `usr/`, `var/` at the top level) and
  `debian/*.install` files say where each part goes. The documentation mentions a `sparse/` folder;
  the real adaptations we read do not use it.
- Three binary packages per device: a metapackage `adaptation-<vendor>-<model>`, a
  `adaptation-<model>-configs` package and, when the Android container needs changes,
  `adaptation-<model>-android`.
- **Android container overlay:** files in `/usr/lib/droid-system-overlay/` (for `/system`) and
  `/usr/lib/droid-vendor-overlay/` (for `/vendor`) are overlaid on the container at run time. The
  vendor overlay does not change the partition; we do not use it.
- **Notch and corners:** `/var/lib/droidian/phosh-notch/halium.json`.
- **Device settings:** `/usr/lib/droidian/device/` (camera blacklist, MTP support, hostname...).
- Version numbers are free-form; ours is the build date.

## The kernel

- Droidian builds the kernel as `linux-android-<vendor>-<model>`: the kernel tree carries a
  `debian/` folder with a `kernel-info.mk` that `linux-packaging-snippets` turns into the
  `linux-image-*`, `linux-bootimage-*` and `linux-headers-*` packages.
- The boot image uses the initramfs of the `linux-initramfs-halium-generic` package and a command
  line that includes `apparmor=1 security=apparmor droidian.lvm.prefer`.

**What we do instead:** our kernel lives in its own repository and is published as plain files. The
`bootimage/` folder repackages a release into a `linux-bootimage-*` package with the same file
layout. Moving to the canonical form (a `debian/` folder in the kernel tree) is possible later.

## The image

- `droidian-images/droidian` holds `devices.yml`; a `community_devices.yml` next to
  `generate_device_recipe.py` replaces it for community ports.
- `generate_device_recipe.py <product> <arch> <edition> <variant> <apilevel>` writes a `debos`
  recipe; `debos` builds the rootfs inside the `quay.io/droidian/rootfs-builder` container.
- For `type: image` the output is a zip with `flash_all.sh`, `boot.img`, `dtbo.img` and a sparse
  `userdata.img` that holds an LVM volume group (`droidian`) with the root filesystem.
- `use_internal_repository: true` makes the build read extra packages from the `apt/` folder of the
  builder checkout, as a flat repository (`Packages` file, `trusted=yes`).

## Still a guess

- That `adaptation-hybris-api30-phone` and the other packages we depend on exist under these names
  in the current archive. The names were taken from the miatoll adaptation (`api29`) and from the
  documentation.
- That `droid-system-overlay/bin/` replaces `/system/bin/` files in the container the way
  `droid-system-overlay/bin/tc` does in the miatoll package **[hypothesis]**.
