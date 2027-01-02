# Documentation: droidian-xiaomi-ginkgo

## Evidence levels

| Tag | Meaning |
| --- | --- |
| **[device]** | Observed on a real Redmi Note 8. |
| **[offline]** | Reproduced on a PC (build, test, parse). |
| **[source]** | Read from source code or documentation, not run. |
| **[hypothesis]** | Plausible, unproven. Do not rely on it. |

## Index

| Document | What is in it |
| --- | --- |
| [droidian-structure.md](droidian-structure.md) | How real Droidian adaptations are laid out, what we copied and what is still a guess |
| [build-pipeline.md](build-pipeline.md) | The three CI jobs, what each assumes, what to check when one fails |
| [boot-image.md](boot-image.md) | The boot image, the command line, what differs from the Ubuntu Touch one |
| [vndservicemanager.md](vndservicemanager.md) | Why the Android container runs our service manager |
| [crash-traces.md](crash-traces.md) | The two settings that keep a crash trace (panic on oops, persistent journal) and where to read it |
| [waydroid.md](waydroid.md) | The binder nodes, what starts, and the whole-phone reboot that is still open |
| [bluetooth.md](bluetooth.md) | The `/dev/vhci` fix, the slow first start of `bluebinder`, what is open |
| [audio.md](audio.md) | Why the speaker was silent, the tests, and the audio policy fix |
| [notch.md](notch.md) | The notch description and how it was converted |
| [flashing.md](flashing.md) | Flashing, backups, getting back to MIUI |
| [open-issues.md](open-issues.md) | What is untested or still to do |

The kernel, the DTB/dtbo pair and the bootloader behaviour are documented in the
[kernel repository](https://github.com/OpenGinkgo/halium-kernel-xiaomi-ginkgo/blob/main/docs/README.md)
and the [Ubuntu Touch repository](https://github.com/Sysrchive/ubuntu-touch-xiaomi-ginkgo/blob/main/docs/README.md).
