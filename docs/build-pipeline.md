# Build pipeline

Workflow: `.github/workflows/build.yml`. Everything runs on GitHub's arm64 runners, like Droidian's
own builds.

| Job | What it does | Status |
| --- | --- | --- |
| `package` | Checks the version is a date, builds the three adaptation packages, runs the `vndservicemanager` tests | Runs green on the arm64 runner **[device]** (CI); the tests also ran on a PC **[offline]** |
| `bootimage` | Downloads a kernel release, gets Droidian's initramfs, builds `boot.img` and the `linux-bootimage-*` packages | Runs green **[device]** (CI); its boot image booted the phone |
| `image` | Puts all packages in a flat apt repository and runs Droidian's builder (`debos`) | Runs green **[device]** (CI); the image it produced booted the phone |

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

## Releases

A fourth job, `release`, needs the other three, downloads their artifacts and uploads them to a
GitHub release. Which release depends on what started the run:

| Started by | Release |
| --- | --- |
| A tag `v*` | That tag. Created as a pre-release if missing; if you made it by hand, its title and notes stay and the files are added |
| A manual run with `release_tag` set | That tag, the same way (the run builds `main`, not the tag's commit) |
| A push to `main` or `dev` | `continuous`: deleted and recreated as a pre-release on every push, like in the kernel repository |
| A pull request, or a manual run without `release_tag` | None |

Files attached:

| File | From |
| --- | --- |
| `*.zip` (flashable image, with `flash_all.sh`) | `image` job |
| `boot.img`, `dtbo.img`, `linux-bootimage-*.deb` | `bootimage` job |
| `adaptation-*.deb` | `package` job |
| `SHA256SUMS` | computed over the files above |

- **Docs-only pushes** (`docs/**`, `*.md`) do not start the workflow, so `continuous` is not refreshed
  by them. Tags always run.
- **Tag pushes** use the workflow file of the tagged commit, so the tag must be on a commit that already
  contains the `release` job. A tag created before the job existed (like `v0.1.0`) uploads nothing when
  re-run; use a manual run with `release_tag` instead (Actions, "Run workflow", branch `main`) and say
  in the notes that the files come from `main`.
- **Size:** GitHub release assets are limited to 2 GiB each. The job fails with a message if a file is
  larger **[source]**; the size of our image zip has not been checked yet **[hypothesis]**.
- **Kernel:** the `bootimage` job downloads the kernel release named by `kernel_tag` (default
  `continuous`, which moves). For a release, run manually with a fixed kernel tag so the files can be
  reproduced.
- **Concurrency:** a newer push cancels the older run of the same branch; releases of the same target
  are serialised so two runs cannot delete each other's `continuous`.

## Local

```bash
dpkg-buildpackage -us -uc -b                       # packages (arm64 host)
dpkg-buildpackage -us -uc -b -d -a arm64           # cross, needs gcc-aarch64-linux-gnu
MKBOOTIMG=/path/to/mkbootimg.py bootimage/build.sh KERNEL_DIR INITRD SNIPPETS_DIR out 2026.12.29
```
