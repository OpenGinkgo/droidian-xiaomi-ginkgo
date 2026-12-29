# The notch

Phosh reads the display shape from `/var/lib/droidian/phosh-notch/halium.json` on Droidian
(format copied from the miatoll adaptation **[source]**) and keeps the top bar clear of the cutout,
so the clock moves to the side. Whether it does exactly that on this phone is untested.

## Where the numbers come from

LineageOS' device tree for ginkgo
([overlay/frameworks/base/core/res/res/values/config.xml](https://github.com/LineageOS/android_device_xiaomi_ginkgo/blob/lineage-24.0/overlay/frameworks/base/core/res/res/values/config.xml),
branch `lineage-24.0`):

| Android value | Meaning |
| --- | --- |
| `config_mainBuiltInDisplayCutout` = `M -80,0 L -80,80 L 80,80 L 80,0 Z` | a 160 x 80 px rectangle, origin at the **top centre** |
| `rounded_corner_radius_top` = 106 px, `_bottom` = 108 px | corner radii |
| `status_bar_height_portrait` = 80 px | status bar height |

Phosh's file uses the **top-left corner** as origin, so on a 1080 px wide panel every x gets +540:
`-80 -> 460`, `80 -> 620`. The result, in the path style of the miatoll file:
`L 460,0 L 460,80 L 620,80 L 620,0 L 540,0`. The file has one `border-radius`; we use the top value (106).

## Limits

- The real cutout is a drop shape; Android's rectangle is an approximation (bigger than the drop,
  which errs on the safe side for the clock).
- The path syntax comes from one example file. If Phosh ignores it, compare with the miatoll one.
- A second format exists in newer Phosh/gmobile (`/usr/share/gmobile/display-panels/<compatible>.json`).
  We have not verified its keys, so we ship only the Droidian one **[hypothesis]**.
- The Redmi Note 8T (`willow`) has a different panel size; not covered.

## Check on the device

```bash
cat /var/lib/droidian/phosh-notch/halium.json
```

Then look at the top bar: the clock should not sit behind the camera. Send a screenshot.
