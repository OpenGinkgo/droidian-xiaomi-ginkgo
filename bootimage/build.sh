#!/bin/bash
# Build boot.img and the linux-bootimage-* Debian packages from a kernel release of
# OpenGinkgo/halium-kernel-xiaomi-ginkgo and Droidian's generic Halium initramfs.
#
# Usage: bootimage/build.sh KERNEL_DIR INITRAMFS SNIPPETS_DIR OUT_DIR VERSION
#   KERNEL_DIR    Image.gz, trinket.dtb, dtbo.img and SHA256SUMS of one kernel release
#   INITRAMFS     initrd.img-halium-generic (from the linux-initramfs-halium-generic package)
#   SNIPPETS_DIR  a checkout of droidian/linux-packaging-snippets (flash-bootimage templates)
#   OUT_DIR       where boot.img, dtbo.img and the .deb files go
#   VERSION       package version, CalVer such as 2026.12.29
# Environment: MKBOOTIMG (path to mkbootimg.py)
set -euo pipefail

if [ "$#" -ne 5 ]; then
    sed -n "2,11p" "$0" | sed 's/^# \{0,1\}//'
    exit 1
fi

KERNEL_DIR=$(realpath "$1")
INITRAMFS=$(realpath "$2")
SNIPPETS=$(realpath "$3")
mkdir -p "$4"
OUT=$(realpath "$4")
VERSION=$5

HERE=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=kernel-info.conf
source "$HERE/kernel-info.conf"

REL="$KERNEL_BASE_VERSION-$DEVICE_VENDOR-$DEVICE_MODEL"

for f in Image.gz trinket.dtb dtbo.img SHA256SUMS; do
    [ -f "$KERNEL_DIR/$f" ] || { echo "missing $KERNEL_DIR/$f" >&2; exit 1; }
done
[ -f "$INITRAMFS" ] || { echo "missing initramfs $INITRAMFS" >&2; exit 1; }

# The DTB and the dtbo are a matched pair: only ever use both from the same release.
(cd "$KERNEL_DIR" && grep -E ' (\*|)(Image.gz|trinket.dtb|dtbo.img)$' SHA256SUMS | sha256sum --check --strict)

# MKBOOTIMG: path to mkbootimg.py from LineageOS/android_system_tools_mkbootimg (lineage-20.0),
# the one the Ubuntu Touch port used for the images that booted.
MKBOOTIMG=${MKBOOTIMG:-mkbootimg}
command -v "$MKBOOTIMG" >/dev/null || { echo "mkbootimg not found, set MKBOOTIMG" >&2; exit 1; }

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

echo "== boot.img"
"$MKBOOTIMG" \
    --kernel "$KERNEL_DIR/Image.gz" \
    --ramdisk "$INITRAMFS" \
    --dtb "$KERNEL_DIR/trinket.dtb" \
    --dtb_offset "$BOOTIMG_DTB_OFFSET" \
    --header_version "$BOOTIMG_HEADER_VERSION" \
    --pagesize "$BOOTIMG_PAGESIZE" \
    --base "$BOOTIMG_BASE" \
    --kernel_offset "$BOOTIMG_KERNEL_OFFSET" \
    --ramdisk_offset "$BOOTIMG_RAMDISK_OFFSET" \
    --second_offset "$BOOTIMG_SECOND_OFFSET" \
    --tags_offset "$BOOTIMG_TAGS_OFFSET" \
    --os_version "$BOOTIMG_OS_VERSION" \
    --os_patch_level "$BOOTIMG_OS_PATCH_LEVEL" \
    --cmdline "$BOOTIMG_CMDLINE" \
    -o "$OUT/boot.img"
# Same tail as the Ubuntu Touch images that booted (deviceinfo_bootimg_tailtype="SEAndroid")
printf 'SEANDROIDENFORCE' >> "$OUT/boot.img"
cp "$KERNEL_DIR/dtbo.img" "$OUT/dtbo.img"

# The header holds 512 + 1024 characters (mkbootimg splits it); an Ubuntu Touch image with a
# 600-character line booted on this device. Refuse anything near the limit.
if [ "${#BOOTIMG_CMDLINE}" -gt 1000 ]; then
    echo "command line is ${#BOOTIMG_CMDLINE} characters, too long" >&2
    exit 1
fi

echo "== linux-bootimage-$REL $VERSION"
PKG="$WORK/pkg"
mkdir -p "$PKG/DEBIAN" "$PKG/boot" "$PKG/usr/lib/flash-bootimage"
cp "$OUT/boot.img" "$PKG/boot/boot.img-$REL"
cp "$OUT/dtbo.img" "$PKG/boot/dtbo.img-$REL"

# flash-bootimage settings, generated like Droidian's kernel-snippet.mk does it
CONF="$PKG/usr/lib/flash-bootimage/$REL.conf"
sed -e "s|@KERNEL_BASE_VERSION@|$KERNEL_BASE_VERSION|g" \
    -e "s|@VARIANT@|android|g" \
    -e "s|@FLASH_INFO_MANUFACTURER@||g" \
    -e "s|@FLASH_INFO_MODEL@||g" \
    -e "s|@FLASH_INFO_CPU@|$FLASH_INFO_CPU|g" \
    -e "s|@FLASH_INFO_DEVICE_IDS@|$FLASH_INFO_DEVICE_IDS|g" \
    "$SNIPPETS/flash-bootimage-template.in" > "$CONF"
cat "$SNIPPETS/flash-bootimage-template-aonly-extend.in" >> "$CONF"
cat "$SNIPPETS/flash-bootimage-template-no-vbmeta.in" >> "$CONF"

# postinst: Droidian's, without the depmod line (this kernel ships no modules)
sed -e "s|@KERNEL_RELEASE@|$REL|g" -e '/^depmod /d' \
    "$SNIPPETS/linux-bootimage.postinst.in" > "$PKG/DEBIAN/postinst"
chmod 0755 "$PKG/DEBIAN/postinst"

SIZE=$(du -sk "$PKG" | cut -f1)
cat > "$PKG/DEBIAN/control" <<CTL
Package: linux-bootimage-$REL
Version: $VERSION
Architecture: arm64
Maintainer: OpenGinkgo <openginkgo@proton.me>
Section: kernel
Priority: optional
Installed-Size: $SIZE
Pre-Depends: flash-bootimage (>= 4)
Description: Linux kernel for $DEVICE_FULL_NAME - Android Boot Image
 Boot image and dtbo image built from OpenGinkgo/halium-kernel-xiaomi-ginkgo
 with Droidian's Halium initramfs. The dtbo.img matches the DTB inside boot.img;
 never flash one without the other.
CTL
dpkg-deb --root-owner-group --build "$PKG" "$OUT/linux-bootimage-${REL}_${VERSION}_arm64.deb"

echo "== linux-bootimage-$DEVICE_VENDOR-$DEVICE_MODEL $VERSION (alias)"
ALIAS="$WORK/alias"
mkdir -p "$ALIAS/DEBIAN"
cat > "$ALIAS/DEBIAN/control" <<CTL
Package: linux-bootimage-$DEVICE_VENDOR-$DEVICE_MODEL
Version: $VERSION
Architecture: arm64
Maintainer: OpenGinkgo <openginkgo@proton.me>
Section: kernel
Priority: optional
Depends: linux-bootimage-$REL (= $VERSION)
Description: Linux kernel for $DEVICE_FULL_NAME - Android Boot Image (latest)
 This package depends on the latest boot image available for the $DEVICE_FULL_NAME.
CTL
dpkg-deb --root-owner-group --build "$ALIAS" "$OUT/linux-bootimage-${DEVICE_VENDOR}-${DEVICE_MODEL}_${VERSION}_arm64.deb"

ls -l "$OUT"
