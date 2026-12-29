# Flashing

The image zip comes from Droidian's flashing template **[source]**. `flash_all.sh`:

1. waits for a device whose `fastboot getvar product` is `ginkgo` or `willow`
   (if yours reports something else, the script finds no device: tell us the value);
2. flashes `boot`, `dtbo` and **`userdata`** (the root filesystem lives in LVM volumes on `userdata`).

It does not touch `vendor`, `system`, `modem`, `persist` or the bootloader.

**It erases userdata.** The MIUI system partition stays as it is, so going back to MIUI or LineageOS
only needs their images again.

## Before

1. The phone must run **MIUI 12.5 (Android 11)** firmware: its `vendor` is what the container uses.
2. Back up `boot` and `dtbo` of what is installed now (recipe in the Ubuntu Touch repository,
   `docs/testing-on-device.md`) and keep a ROM to restore.
3. Unlocked bootloader. Droidian's notes say that with Android 11 vendors, vbmeta verification
   should be off; the MIUI fastboot ROM script did that on our device **[device]**.

## Flash

```bash
unzip droidian-*-xiaomi_ginkgo-*.zip -d droidian-ginkgo && cd droidian-ginkgo
./flash_all.sh            # maybe as root
```

The default passcode is `1234` **[source]**.

## Back to Ubuntu Touch or Lineage

Flash their images as before (`dtbo`, `boot`, `system`). Droidian lives in `userdata`, so nothing of
it is left in `system`.
