# OpenWrt 25.12 for GL.iNet GL-SFT1200 (Opal) — GitHub mirror

**Community build. NOT official OpenWrt.**

> **Read-only mirror.** The canonical repository, issue tracker and CI live on
> Codeberg: <https://codeberg.org/kjansik/openwrt-for-sft1200>. This GitHub
> repository exists so the build can be found and downloaded from here; see
> [MIRROR.md](MIRROR.md) for how it is kept in step and where to report bugs.
>
> Only the `github-mirror` branch is maintained here. Upstream `main` and the
> integration branch `sync` stay on Codeberg. Tags carry the same names as on
> Codeberg but not the same commits: the mirror drops `.github/workflows/`, the
> `v1`-`v4` tags predate this branch and point at earlier commits, and
> `v5-sft1200-25.12` exists only on Codeberg. `v6`, `v7` and `v8` point at
> mirror commits that carry the same images without `.github/workflows/`.

## Download — release `v8-sft1200-25.12`

Built from source commit `9d2ddae` (PR #4 on top of `1c1cc8d`, which is PR #3
on top of the v8 release commit `2101b5d`, whose parent is the original v8
build commit `4ca8108`; the release commit only adds the images and the
documentation). This release adds Wi-Fi forwarding through HNAT, packet
steering of eth0 RX to the Wi-Fi CPU and a kernel built with `-O2`;
`images/version.buildinfo` records `r0-9d2ddae`. Provenance — `*.manifest`,
`config.buildinfo`, `feeds.buildinfo`, `version.buildinfo`, `SHA256SUMS` —
sits next to the images.

> **V8 rebuild note (2026-12-19):** V8 number, name, features and measurements
> are unchanged. The assets were rebuilt from `9d2ddae` (PR #4 on top of the
> previous rebuild `1c1cc8d`, which carried PR #3). PR #4 moves the Wi-Fi
> factory calibration reads from direct MTD access to the `calibration@800`
> nvmem cell in the Opal DTS and drops the dead `CONFIG_SFAX8_FACTORY_READ`
> paths and unused ATE factory ioctl code, so `sf_smac` no longer touches MTD.
> No package or config changes: the manifest differs only in `base-files`
> (`1~1c1cc8d` -> `1~9d2ddae`). The first v8 upload reported `r0-4ca8108`; the
> previous rebuild reported `r0-1c1cc8d`; this rebuild reports `r0-9d2ddae`.

- sysupgrade.tar (from a running OpenWrt):
  https://raw.githubusercontent.com/kjansik/openwrt-for-sft1200/v8-sft1200-25.12/images/openwrt-siflower-sf19a2890-glinet_gl-sft1200-squashfs-sysupgrade.tar
- factory.img (U-Boot recovery only):
  https://raw.githubusercontent.com/kjansik/openwrt-for-sft1200/v8-sft1200-25.12/images/openwrt-siflower-sf19a2890-glinet_gl-sft1200-squashfs-factory.img
- checksums:
  https://raw.githubusercontent.com/kjansik/openwrt-for-sft1200/v8-sft1200-25.12/images/SHA256SUMS

Verify before flashing: download the two images, the four provenance files and
`SHA256SUMS` from the same ref, put them in one directory and run
`sha256sum -c SHA256SUMS`.

URL shapes differ per host: GitHub serves `raw.githubusercontent.com/<owner>/<repo>/<tag>/<path>`,
while `raw/tag/...` is the Forgejo shape and does not exist here. For a link that
never moves, replace the tag with a commit SHA.

Previous releases: [`v7-sft1200-25.12`](https://github.com/kjansik/openwrt-for-sft1200/tree/v7-sft1200-25.12/images),
[`v6-sft1200-25.12`](https://github.com/kjansik/openwrt-for-sft1200/tree/v6-sft1200-25.12/images)
and [`v4-sft1200-25.12`](https://github.com/kjansik/openwrt-for-sft1200/tree/v4-sft1200-25.12/images)
— kept as they were released, for images already downloaded from them. Release
notes are on Codeberg:
<https://codeberg.org/kjansik/openwrt-for-sft1200/releases>.

## What this is

OpenWrt 25.12 for the SFT1200 (target `siflower/sf19a2890`, device
`glinet_gl-sft1200`, kernel 6.12.112) with the driver and script fixes needed to
use it as a travel router with a working 5 GHz repeater: 5 GHz AP + STA on one
radio, LuCI, travelmate, WireGuard, OpenVPN, tinc. Release config:
`configs/sft1200-25.12.config`. Since v8, routed IPv4 Wi-Fi flows are offloaded
by HNAT; measurements are in `README.sft1200.md`.

Read [README.sft1200.md](README.sft1200.md) before flashing — it carries the
known limitations (5 GHz defaults to VHT80 with AP + STA on one radio, radio1
needs a fixed non-DFS channel, travelmate needs the shipped STA vif removed),
the flashing procedure, the provenance check and the patch list.

## Flashing

- `sysupgrade.tar` — from a running OpenWrt (LuCI → Flash Firmware)
- `factory.img` — U-Boot recovery only

NEVER flash mtd0–mtd3 (spl / u-boot / u-boot-env / factory): factory holds the
WiFi calibration and MAC addresses. Back it up first:

    dd if=/dev/mtd3ro of=/tmp/factory.bin
    scp root@<ip>:/tmp/factory.bin .

Keep GL.iNet U-Boot recovery (192.168.1.1 with reset held) available.

## Licence

GPL-2.0 — see [COPYING](COPYING). The corresponding source for every released
image is this repository at the released tag, including
`configs/sft1200-25.12.config`.
