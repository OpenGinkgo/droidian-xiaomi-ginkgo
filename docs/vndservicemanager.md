# vndservicemanager without SELinux

Ubuntu Touch needs AppArmor for click apps. This kernel (4.14) can run only one major security
module, so SELinux is off. The vendor's `vndservicemanager` aborts without SELinux and the
graphics composer then never registers.

The Ubuntu Touch repository has the full story, the binder wire format we learned from the device
and the design limits:
[vndservicemanager-without-selinux.md](https://github.com/OpenGinkgo/ubuntu-touch-xiaomi-ginkgo/blob/main/docs/vndservicemanager-without-selinux.md).
There the program ran as the context manager of `/dev/vndbinder`, the composer registered and Lomiri
booted with AppArmor enforcing **[device]**.

## How it is installed here

1. `adaptation-ginkgo-android` installs the static aarch64 binary as
   `/usr/lib/droid-system-overlay/bin/vndservicemanager` and
   `/usr/lib/droid-system-overlay/etc/init/00-ginkgo-vndservicemanager.rc`.
2. The rc defines `service vndservicemanager /system/bin/vndservicemanager /dev/vndbinder`. Android
   init reads `/system/etc/init` before `/vendor/etc/init` and ignores a second definition of the
   same service, so ours wins **[device]** (on the Ubuntu Touch image, same init).
3. The vendor partition is untouched.

**[hypothesis]** Droidian's overlay puts these files at `/system/bin` and `/system/etc/init` inside
the container. If the service does not start, check that first:

```bash
sudo lxc-attach -n android -- /system/bin/ls -l /system/bin/vndservicemanager /system/etc/init/00-ginkgo-vndservicemanager.rc
pgrep -af vndservicemanager
```

## Source

`tools/vndservicemanager/` is a copy of the one in the Ubuntu Touch repository. `make -C
tools/vndservicemanager test` runs 75 checks with ASAN and UBSAN **[offline]**; the package build
runs them on arm64. Fix bugs in both places until the two repositories share one source.
