# AI assistance

This project was built together with Claude (Anthropic), used through Claude Code.

## What Claude did here

- Studied Droidian's adaptation packages and image builder and wrote this adaptation, the packaging
  and the CI.
- Wrote `tools/vndservicemanager` (also used by the Ubuntu Touch port) and its tests.
- Wrote the documentation in `docs/`.

Every claim about the real device is tested by the maintainers on a Redmi Note 8: Claude cannot
touch the hardware. Anything not tagged **[device]** in `docs/` is a reading of logs or source code,
or a hypothesis.

## Notes for AI-assisted sessions

- Keep the evidence tags (**[device]**, **[offline]**, **[source]**, **[hypothesis]**) when editing docs.
- Never treat something as certain until it has been seen on the device.
- Code and documentation are written in English and kept clean; one document per subject.
- Do not modify the `vendor` partition or anything outside `boot`, `dtbo` and `userdata`.
- Work lands on the `dev` branch first; the maintainers merge to `main`.
