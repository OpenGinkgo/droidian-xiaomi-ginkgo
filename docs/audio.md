# Audio

Status: the speaker plays **[device]**. Everything else (microphone, headphone jack, calls, the
`primary output` stream) is untested. Evidence tags are explained in [README.md](README.md).

## What was wrong

PulseAudio started, the `droid_card.primary` card showed up with all its ports, but the only sink was
`sink.fake.sco` **[device]**. The journal said:

```
Couldn't find compatible configuration for mix port "primary output"
Failed to open output stream.
Couldn't find compatible configuration for mix port "deep_buffer"
Failed to open output stream.
```

Droidian loads the card with `module-droid-card rate=48000` (`default.pa.droid`), i.e. 16-bit,
48000 Hz, stereo **[device]**. The vendor's policy file, `/vendor/etc/audio/audio_policy_configuration.xml`,
declares the `deep_buffer` mix port as `AUDIO_FORMAT_PCM_24_BIT_PACKED`, so the module finds no
matching profile.

## Where the file is

The vendor has two policy files. The module reads the one under `audio/`
(`/vendor/etc/audio/audio_policy_configuration.xml`), not `/vendor/etc/audio_policy_configuration.xml`.
A first attempt on the wrong file changed nothing **[device]**. The string above does not appear in the
`pulseaudio-modules-droid` source I read; which library prints it was found on the device with `grep`
over the module directory and is not verified here.

## Tests on the device

| Test | Result |
| --- | --- |
| Bind-mount a copy with `deep_buffer` set to `AUDIO_FORMAT_PCM_16_BIT`, restart PulseAudio | `sink.deep_buffer` appears and the speaker plays **[device]** |
| Unmount it and restart | Back to `sink.fake.sco` only **[device]**; `cmp` shows the files differ at line 68 |
| Reboot with nothing mounted | `sink.fake.sco` only **[device]** |
| Change `primary output` to 16-bit instead | `sink.primary_output` appears **[device]**; that the speaker stays silent was reported to me, not verified |

## The fix

`ginkgo-audio-policy.service` runs `/usr/libexec/ginkgo-audio-policy` at boot, before
`systemd-user-sessions.service`. It writes a copy of the vendor file to `/run/ginkgo-audio/` with only
the `deep_buffer` profile changed and bind-mounts it over the original. The vendor partition is not
touched and no vendor file is stored in this repository, so the copy follows whatever the vendor ships.

If the vendor file already uses 16-bit for `deep_buffer`, or the result is not an audio policy, the
script leaves the original in place.

Not tested end to end yet: that this service, installed from the package, makes the sink appear after
a cold boot **[hypothesis]**.

## The name of the sink

The droid module names the sink `sink.deep_buffer` and describes it as "Droid sink deep_buffer"; the
text is built in the module's `droid-sink.c` **[source]**, so no other Droidian device shows a nicer
name either. `/etc/pulse/arm_droid_card_custom.pa` takes the place of the default `module-droid-card`
line in `default.pa.droid` (which includes it when it exists), repeats that line, and renames the sink
with `update-sink-proplist`, guarded by `.nofail` so a missing sink cannot stop PulseAudio.
On the test phone, after installing package `2027.01.01` and rebooting, the sink is described as "Internal Speaker" **[device]**.
The default line is copied from the Droidian version on the test phone and must be kept in step with it **[hypothesis]**.

The sink also carries the earpiece and headphone ports, so the name is a compromise.
`pacmd` cannot be used to try it by hand: `default.pa.droid` does not load `module-cli-protocol-unix`
("The daemon does not respond") **[device]**.

## Open

- `primary output` (24-bit packed in the vendor file) still gets no sink. Calls and low-latency
  playback may need it.
- Microphone, headphone jack, earpiece and call audio.
- Bluetooth audio (A2DP) works with a headset **[device]**, after the kernel got the virtual HCI driver, see [open-issues.md](open-issues.md).
