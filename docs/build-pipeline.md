# Build pipeline

Workflow: `.github/workflows/build.yml`. Everything runs on GitHub's arm64 runners, like Droidian's
own builds.

| Job | What it does | Status |
| --- | --- | --- |
| `package` | Checks the version is a date, builds the three adaptation packages, runs the `vndservicemanager` tests | The cross-build and the tests ran on a PC **[offline]**; the arm64 runner has not run |
| `bootimage` | Downloads a kernel release, gets Droidian's initramfs, builds `boot.img` and the `linux-bootimage-*` packages | `bootimage/build.sh` ran with dummy inputs **[offline]**; the download steps have not run |
| `image` | Puts all packages in a flat apt repository and runs Droidian's builder (`debos`) | Not run **[hypothesis]** |

Manual run inputs: `kernel_tag` (default `continuous`; use a `v*` tag for a reproducible image) and
`droidian_version` (default `101.20261023`, the Droidian release published on 2026-10-23 **[source]**,
the archive snapshot of the same name).

**Why not `next`:** the first run on `next` failed in `debos` with `gnome-control-center` needing
`libaccountsservice0 (>= 23.13.9)` that the snapshot could not provide: the nightly archive was
inconsistent that day **[device]** (CI log). A release snapshot is a fixed, consistent set, which is also
what Droidian's own stable images use. If a release is superseded, take the newest tag from
[droidian-images/droidian releases](https://github.com/droidian-images/droidian/releases): the part after
`droidian/` is the version.

## The first things to check when a job fails

`bootimage`, step "Fetch Droidian's Halium initramfs":
- The archive URL `http://releases.droidian.org/snapshots/<version> rolling main` and the key come
  from Droidian's `rootfs-templates/recipes/droidian_base.yaml` **[source]**. If `apt-get download
  linux-initramfs-halium-generic` cannot find the package, try another release version (see above).
- The initramfs path inside the package, `usr/lib/<multiarch>/halium-generic-initramfs/initrd.img-halium-generic`,
  comes from `linux-packaging-snippets` **[source]**; the step searches for the file name.

`image`:
- `generate_device_recipe.py xiaomi_ginkgo arm64 phosh phone 30` must list the product; the
  `community_devices.yml` file is copied next to it.
- `apt-get` cannot find `adaptation-hybris-api30-phone`: the archive may name it differently; look at
  `devices.yml` in `droidian-images/droidian` for the current `api30` entries.
- The builder container needs `--privileged` and `/dev` (see Droidian's workflow); GitHub's runner
  allows it, a local Docker may need more.

## Local

```bash
dpkg-buildpackage -us -uc -b                       # packages (arm64 host)
dpkg-buildpackage -us -uc -b -d -a arm64           # cross, needs gcc-aarch64-linux-gnu
MKBOOTIMG=/path/to/mkbootimg.py bootimage/build.sh KERNEL_DIR INITRD SNIPPETS_DIR out 2026.12.29
```
