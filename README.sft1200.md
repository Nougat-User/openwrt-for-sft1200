# OpenWrt 25.12 for GL.iNet GL-SFT1200 (Opal) — SiFlower SF19A28

**Community build. NOT official OpenWrt.**

## Download

Release `v8-sft1200-25.12`. The images in `images/` were built from commit
`9d2ddae` (`git rev-parse v8-sft1200-25.12^`); the tagged commit itself adds
only the images, this documentation and the build provenance. Both images and
the build provenance are in `images/`; the release page points at the same tag:

> **V8 rebuild note (2026-12-19):** V8 number and features are unchanged. The
> published images were rebuilt from `9d2ddae` (PR #4 on top of the previous
> rebuild `1c1cc8d`, which carried PR #3). PR #4 moves the Wi-Fi factory
> calibration reads from direct MTD access to the `calibration@800` nvmem cell
> in the Opal DTS; it also removes the dead `CONFIG_SFAX8_FACTORY_READ` paths
> and the unused ATE factory ioctl code, so `sf_smac` no longer touches MTD.
> No package or config changes: the manifest differs only in `base-files`
> (`1~1c1cc8d` -> `1~9d2ddae`). The original upload reported `r0-4ca8108`;
> the previous rebuild reported `r0-1c1cc8d`; this rebuild reports `r0-9d2ddae`.
> Verified on the Opal with sysupgrade preserving config: calibration loaded
> from the factory partition (`XO config value : 3`, txpower table from the
> factory partition), both radios came up and network/SSH worked.

https://codeberg.org/kjansik/openwrt-for-sft1200/releases/tag/v8-sft1200-25.12

- sysupgrade.tar (from a running OpenWrt):
  https://codeberg.org/kjansik/openwrt-for-sft1200/raw/tag/v8-sft1200-25.12/images/openwrt-siflower-sf19a2890-glinet_gl-sft1200-squashfs-sysupgrade.tar
- factory.img (U-Boot recovery only):
  https://codeberg.org/kjansik/openwrt-for-sft1200/raw/tag/v8-sft1200-25.12/images/openwrt-siflower-sf19a2890-glinet_gl-sft1200-squashfs-factory.img
- checksums and provenance:
  https://codeberg.org/kjansik/openwrt-for-sft1200/raw/tag/v8-sft1200-25.12/images/SHA256SUMS
  (`*.manifest`, `config.buildinfo`, `feeds.buildinfo`, `version.buildinfo`
  are published next to the images)

For a frozen link that never moves even if the tag is ever re-pointed, swap
`tag/v8-sft1200-25.12` for `commit/<sha>`, using the full SHA that
`git rev-parse v8-sft1200-25.12` prints: `raw/commit/<sha>/...` returns the
same bytes.

v2 shipped neither `luci-base` nor `uhttpd` because the LuCI feed was missing
from the build tree, although the config asked for it; `travelmate` and `tinc`
were missing for the same reason. v3 restores all of them. v4 only changes
the log level of the two txpower-table fallback lines, which are expected on
this board: no package or behaviour change.

v5 moves the driver to scada's `25.12-sft1200-v5` (`8a8a923f`) and keeps this
fork's travel-router package set. From V5 it takes the WPA3 external-auth
fixes, the 802.11r hint, the chanctx leak/reconnect fixes and the real station
statistics. It does not take the `extras-oc-not-recommended` branch: no CPU
overclock, no packet steering, no HNAT changes. Only the two 5 GHz repeater
pieces of that branch are included, as reviewable edits: the `vht_5g` module
parameter and the channel-width guard plus in-place chanctx resync.
travelmate, tinc, WireGuard, LuCI and the provenance files stay.

v6 turns the 5 GHz radio to VHT80 and leaves it there: `vht_5g=1` is now the
package default (`/etc/modules.d/0-sf_smac`), `siwifi_main.c` no longer
reports a phantom channel switch when the LMAC merges the AP into the STA's
80 MHz context, and the image defaults radio1 to `htmode=VHT80` on channel 36.
It also enables the firewall flowtable on first boot, and the first-boot
script stopped resetting a configured radio, which used to drop radio1 back to
HT40 after every sysupgrade.

v7 syncs the fullmac driver with upstream `25.12-sft1200-v6` (`b4e830c`, the
`extras-oc-not-recommended` branch) but keeps this build's vanilla profile: no
CPU overclock, no kernel -O2, no HNAT/zero-copy, no DSA packet steering, no
kernel bump (still 6.12.112). Taken from v6 are the driver fixes only — the
standard best-effort EDCA unless `dyn_edca=1` (the old behaviour flipped
best effort to AIFSN 1 / CW 1-3 under load and the AP collided with its own
clients' ACKs), `ampdu_max_cnt_hb`/`ampdu_max_cnt_lb` parameters, the DFS/CAC
fixes (no deadlock between the CAC work and the cb_lock, CAC re-armed on the
new channel after radar, radar pattern detector zeroed), per-station
`tx failed`/`tx retries`, the station lookup that only returns the station
that was asked for, STA chanctx linked before connect and recovered from the
firmware channel, A-MSDU subframe alignment, and the tx power calibration
table plus XO trim read from the factory partition with the XO read little
endian. 2.4 GHz now defaults to HT40 + noscan (144 -> 300 Mbit/s PHY), and the
first-boot script only touches a radio whose generated default network is
still in place.

v8 adds the Wi-Fi forwarding work. HNAT now offloads routed IPv4 TCP/UDP flows
to and from Wi-Fi clients, and offloaded frames for a Wi-Fi client are sent
straight to the radio netdev instead of being dropped by the bridge VLAN
tagger when no LAN cable is present (`80d1036`, `4856816`). Packet steering
puts eth0 RX on the Wi-Fi CPU and restores the masks when a wifi reload
recreates the AP netdevs (`59c74c0`, from scada extras `418e42d`, `8720185`);
the stmmac RX path asks for 192 extra bytes of headroom so the zero-copy
siwifi path no longer copies every frame again (`1caa4ac`, adapted from scada
extras `c988ba8`); and the kernel is built with `-O2` by default for
sf19a2890 (`4ca8108`, from scada extras `613b381`). No CPU overclock and no
kernel bump (still 6.12.112) are included. In local tests on the final build,
5 GHz VHT80 throughput rose from 159-214 to 274-327 Mbit/s down and from 105
to 142 Mbit/s upload; 2.4 GHz HT40 reached 143-145 Mbit/s down and 109 Mbit/s
upload.

Verify before flashing: download the two images, the four provenance files and
`images/SHA256SUMS` from the same ref, put them in one directory and run
`sha256sum -c SHA256SUMS` there. That in-repository file (six lines) is the
authoritative one.

Note on URL shapes (Forgejo): `raw/branch/<name>` works only for branches;
for tags use `raw/tag/<tag>`; for a frozen link use `raw/commit/<sha>`.

Note on hashes: the `.tar`/`.img` hashes in SHA256SUMS identify the exact build
tested on hardware. A rebuild from the same source produces different `.tar`/`.img`
hashes (squashfs timestamps), so compare `*.manifest`, `config.buildinfo`,
`feeds.buildinfo` and `version.buildinfo` from your own
`bin/targets/siflower/sf19a2890/` against the published ones under `images/`.

### What the released image says about itself

`/etc/openwrt_release` inside the published rootfs reports
`DISTRIB_REVISION='r0-9d2ddae'` and `DISTRIB_DESCRIPTION='OpenWrt 25.12-SNAPSHOT
r0-9d2ddae'`, and `images/version.buildinfo` records the same revision.

At build time the tree was on `sync` at commit `9d2ddae` (PR #4 on top of
`1c1cc8d`, which is PR #3 on top of the v8 release commit `2101b5d`, whose
parent is the original v8 build commit `4ca8108`), so `scripts/getver.sh`
records the short hash of HEAD as `r0-9d2ddae`. The release commit created
after the build has `9d2ddae` as its parent and adds only the images, this
documentation and the build provenance; the images were verified on hardware
(sysupgrade preserving config) and `r0-9d2ddae` was read back from the flashed
device. The first v8 upload was built from `4ca8108` and reported `r0-4ca8108`;
the previous rebuild was built from `1c1cc8d` and reported `r0-1c1cc8d`.

So use the provenance files, not the revision string alone, to identify a
release: `images/*.manifest`, `config.buildinfo`, `feeds.buildinfo` and
`version.buildinfo` come from the build that produced the images, and the tag
points at a commit whose parent is the source tree that was built.

OpenWrt 25.12 image for the GL-SFT1200, including the driver and script fixes
needed to use it as a travel router with a working 5 GHz repeater.

## Branches

- `main` mirrors upstream (`scada/openwrt-for-sft1200`) and carries no build
  work. It is the upstream line as it stood at fork time, plus commits that
  were later rewritten, so it can both lack the patches below and contain an
  older variant of them. Do not read `main` as "the current tree".
- `sync` is the integration and build branch: upstream `main` plus the patches
  listed further down. The consistency workflow runs on pushes to it and this
  is the branch the images are built from.
- `v8-hnat-wifi` is the review branch that carries the v8 Wi-Fi forwarding
  changes; the original v8 build was its tip (`4ca8108`). The current v8
  rebuild is `sync` at `9d2ddae`: PR #3 (dropbear Ed25519) plus PR #4
  (factory calibration through nvmem).
- What you download is a tag (`v8-sft1200-25.12`, ...) rendered from `sync`.
  The links above use `raw/tag/<tag>`, so they keep serving the same bytes no
  matter what happens to any branch.

The fork's default branch is still `main`, so the repository front page shows
an upstream snapshot rather than this work; use the release page or the `sync`
branch to see the state the images were built from.

## Build

- Target: siflower / sf19a2890, device glinet_gl-sft1200, kernel 6.12.112
- Config used for releases: configs/sft1200-25.12.config

    cp configs/sft1200-25.12.config .config
    make defconfig
    make -j$(nproc) download
    make -j$(nproc) V=s

The host needs **gawk**, not mawk: include/scan.awk uses the gawk-only
`asort`, and with mawk the build stops at "function asort never defined"
before any rule is defined. On this machine the root-free host tools live in
~/work/.buildhost/root (usable via `source ~/work/.buildhost/env.sh`);
staging_dir/host/bin/awk symlinks to that gawk, and the binary carries the
RUNPATH `$ORIGIN/../lib/x86_64-linux-gnu` so it resolves libsigsegv.so.2
without the environment being set.

Images land in bin/targets/siflower/sf19a2890/.

## Continuous integration

The repository carries the full upstream OpenWrt CI in .github/workflows/.
Those workflows target upstream buildbot and do not build this port. Forgejo
(and therefore Codeberg) only reads the *first* workflow directory it finds,
checking .forgejo/workflows, then .gitea/workflows, then .github/workflows.
Because .forgejo/workflows now exists, the upstream workflows are not run
here at all.

- .forgejo/workflows/sft1200-consistency.yml (hosted runner, ~1 min)
  Runs on push to sync and on pull requests. It does not compile anything.
  It checks that images/ still matches SHA256SUMS, that
  configs/sft1200-25.12.config still enables the packages the sections above
  document, that the in-tree SiFlower fixes are still present **with their
  content** (the patched files are upstream code and survive an upstream sync
  even when the fix inside them is gone, so the job greps for the fixed line
  instead of only testing that the file exists), that no two paths collide
  when case is folded, and that .gitattributes keeps the * -text rule.

  A real buildroot build takes hours. Codeberg's hosted runners are capped at
  2/5/10 minutes and their policy rules out heavy pipelines, so no hosted job
  attempts to compile.

- .forgejo/workflows/sft1200-build.yml (self-hosted runner, manual only)
  Builds the images and collects the provenance files. It only runs through
  workflow_dispatch, never on push. It requires a runner registered on a
  machine you own, labelled sft1200; see the header of that file. It stops
  with an error when `make defconfig` rewrites the shipped config, and it
  compares the built `*.manifest` and `config.buildinfo` against the published
  ones instead of comparing image hashes - a rebuild rewrites the squashfs
  timestamps, so equal image hashes were never a reproducibility test.

## Provenance for the release

The release ships the images together with the build metadata. OpenWrt writes
*.manifest, config.buildinfo, feeds.buildinfo and version.buildinfo next to
the images in bin/targets/siflower/sf19a2890/, and those are what make a
release auditable. They cannot be reconstructed afterwards, so they have to
come from the build that produced the images. Since v3 they are published in
images/ alongside the images:

    scripts/sft1200-collect-provenance.sh

Run it on the build machine, from the top of the repository. It refuses to
copy anything unless the images it finds in the build output are byte
identical to the published ones, so provenance from an unrelated build can
never end up attached to this release. It then updates images/SHA256SUMS.

Either that, or run .forgejo/workflows/sft1200-build.yml on your own runner,
which produces the images and the provenance files together as an artifact.

## What works

- Switch (mxl-gsw1xx, GSW150 variant detection), LAN1/LAN2/WAN, 1 Gbps
- 2.4 GHz AP, 5 GHz AP
- 5 GHz repeater: STA uplink + AP on the same radio, both at 80 MHz (default)
- WPA3 (SAE) uplinks: the external auth request is zeroed and the AKM byte
  order is fixed, so the SAE commit reaches the AP instead of a random address
- 802.11r uplinks: needs `option ieee80211r '1'` on the client STA; the driver
  prints a warning in dmesg when the AP advertises a mobility domain
- `iw station dump` / LuCI report the real tx bitrate and rx bytes for a STA
  vif instead of 1.0 Mbit/s and a few hundred bytes, plus per-station
  `tx failed` / `tx retries`; a lookup only returns the station that was asked
  for, so a client that left no longer looks alive
- standard best-effort EDCA by default (`dyn_edca=0`): the AP no longer moves
  its own EDCA outside 802.11 under upload load and collide with its clients'
  ACKs
- DFS/CAC: a radar event no longer deadlocks against stopping the AP, the CAC
  is re-armed on the new channel, so 5 GHz comes back without a wifi reload
- IPv4 routed Wi-Fi flows offloaded by HNAT (since v8); offloaded frames are
  delivered directly to the radio netdev
- Packet steering keeps eth0 RX on the Wi-Fi CPU and restores masks after a
  wifi reload; stmmac zero-copy RX headroom avoids a second copy in siwifi
- TUN, WireGuard, OpenVPN, tinc
- LuCI web interface (uhttpd + luci-base, bootstrap theme)

## Measured throughput

Single client unless a row says otherwise; 5 GHz repeater (VHT80 AP + VHT80
STA on radio1) with the wired WAN also plugged in.

| path | result |
|---|---|
| Opal to notebook, wired, L2 through the main router | 395 Mbit/s |
| Opal to notebook, 5 GHz Wi-Fi uplink | 102 Mbit/s |
| Opal to internet, wired WAN | 64 Mbit/s |
| Opal to internet, 5 GHz Wi-Fi uplink | 72 Mbit/s |
| Opal to internet, 8 parallel streams | 58 Mbit/s (the ceiling, not per flow) |
| phone speedtest, before / after flow offload | 60/80 -> 127/159 Mbit/s |
| wired 2x2 client, software flow offload only | 123 / 149 Mbit/s |
| wired 2x2 client, HNAT hardware offload | 421 / 449 / 459 Mbit/s |
| main router alone (curl) | 129 Mbit/s |
| **v8**, 5 GHz VHT80 AP, local HTTP, 1 / 3 / 6 flows | **273.6 / 289.3 / 301.5-327.2 Mbit/s** |
| **v8**, 5 GHz VHT80 upload, 256 MiB | **142.3 Mbit/s** |
| **v8**, 2.4 GHz HT40 AP, local HTTP, 1 / 3 / 6 flows | **144.0 / 145.4 / 143.2-144.2 Mbit/s** |
| **v8**, 2.4 GHz HT40 upload, 256 MiB | **109.2 Mbit/s** |

The rows before the flowtable are what identified the bottleneck. The link was
fine: WAN 1 Gbit/s full duplex, 0 % loss, RTT 3.8 ms, MTU 1500, no shaping and
no nft limits on the main router, CPU ~90 % idle during transfers. The cost was
the forward path through conntrack, which the firewall flowtable removes.

Before v8, software offload was not the end of it: a wired 2x2 client still stopped at
123/149 Mbit/s, and so did both radios, which is why 5 GHz and 2.4 GHz measured
the same. The SoC has a NAT engine (HNAT) between the GMAC and its DMA engine;
`dwmac-sf19a2890-hnat.ko` is built in and initialised on every boot, but it
stays idle (`in hw: 0` in `/sys/kernel/debug/sf19a2890-hnat`) until the flowtable
is marked `flags offload` — which fw4 only does for
`firewall.@defaults[0].flow_offloading_hw`. With that set, the same client and
file measured 421/449/459 Mbit/s, i.e. at the line rate of the uplink, with
HNAT forwarding ~286k packets, `failed: 0`, `fwd drop: 0`, `rx error: 0`. That
is what the image enables now; the software flowtable stays as the fallback for
everything HNAT cannot take.

HNAT covers IPv4 TCP/UDP NAPT only — no IPv6, no plain bridging — and it
happens to need the `gsw1xx-8021q` DSA tagging this target uses. Since v8 it
also offloads routed IPv4 TCP/UDP flows to and from Wi-Fi clients: an ingress
hook hands frames from Wi-Fi clients to the engine, and frames the engine
returns for a Wi-Fi client are delivered straight to the radio netdev (the
bridge VLAN tagger would otherwise drop them when no LAN cable is present).
Router-local traffic does not use the forward hook, so downloading to the
router itself is unaffected.

The remaining ceiling in the phone rows is the phone, a 1x1 client (433/325
Mbit/s PHY).

v8 forwarding measurements were taken on 2026-12-14 with Ethernet WAN, a local
HTTP server behind the main router, and an AX200 2x2 client. On 5 GHz VHT80
(channel 36, -30/-31 dBm, link 866.7/520 Mbit/s) the previous v8 pre-port
build (`4856816`) peaked at 159 Mbit/s with one flow, 186 Mbit/s with three
and 190-214 Mbit/s with six, while cpu0 was pegged by softirq; v8 reaches
273.6 / 289.3 / 301.5-327.2 Mbit/s down and 142.3 Mbit/s up (256 MiB POST).
During a six-flow run cpu0 averaged 19.3 % busy (softirq 13.7 %), cpu3 35.9 %
(softirq 29.5 %, max 87.1 %) and cpu1/2 ~2 %, and `tx copy expand` in the
driver `trx_stats` fell from 99.8 % of frames to 0-94 frames per ~500k.

On 2.4 GHz HT40 (channel 7, WPA3-Personal H2E, -34/-35 dBm, 300/240-270 Mbit/s
PHY) v8 reaches 144.0 / 145.4 / 143.2-144.2 Mbit/s down (1 / 3 / 6 flows) and
109.2 Mbit/s up; CPU stays at 3.7-9.3 % per core. The remaining limiter on
both bands is Wi-Fi airtime and retries (`mpdu tx retry` +31k-54k per 20 s on
5 GHz, +43k on 2.4 GHz), not the CPU.

## Known limitations

- 5 GHz runs VHT80 (~867 Mbit/s PHY, 2x2) by default, with the AP and the STA
  uplink on that one radio. Two things make that work. The width guard and the
  in-place chanctx resync keep both vifs in one 80 MHz context, and
  `siwifi_main.c` no longer calls `cfg80211_ch_switch_notify()` when the merge
  does not change the chandef. That notification made hostapd re-apply the
  BSS: clients discarded the cached PSK and re-asked for the passphrase, the
  AP stopped beaconing while it restarted, and CCA/ACS looped at step 6.
  Soak test with the guard: 30 s, beacons steady at ~9.8/s, no
  "should follow" and no "cca channel switch disabled" messages.

  What did not work in v6 - and is fixed in v7 (driver synced with upstream
  25.12-sft1200-v6) - was changing the 5 GHz uplink or running `wifi reload`
  in a live boot. There the driver removed phy1-sta0 and phy1-ap0 and could
  not create them again in that boot:

      netifd: radio1 (…): command failed: Not supported (-122)
      hostapd: Could not read interface phy1-ap0 flags: No such device
      hostapd: nl80211 driver initialization failed

  `wifi down/up radio1` did not recover it, only a reboot did. With the v7
  driver a plain `wifi reload` (which is `ubus call network reload`, so it
  reconfigures every radio) keeps both phy1 vifs, and removing and re-creating
  either of them in a live boot works: phy1-ap0 comes back with
  `AP started: ch=0`, phy1-sta0 with `sta chanctx linked: idx 0 freq 5180`.
  A reload still restarts hostapd for the affected phy, so associated clients
  drop for a moment - schedule it over the wired LAN if the uplink matters.

  To go back to the old HT40 behaviour (for example because your uplink AP
  only does 40 MHz):

      echo 'options sf16a18_fmac vht_5g=0' >> /etc/modules.conf
      uci set wireless.radio1.htmode='HT40'
      uci commit wireless
      reboot

  The gate is in the driver capability, not only in hostapd: with
  `vht_5g=0` and htmode left at VHT80 hostapd never brings the AP up and logs

      nl80211: kernel reports: (extension) channel is disabled
      Could not set channel for kernel driver
      Interface initialization failed
- radio1 must use a fixed NON-DFS channel. With channel=auto the ACS picked a
  DFS channel (104/116), the AP never came up. Channels 36-48 and 149-165 are
  non-DFS; the image defaults to 36, the bottom of the VHT80 block that was
  tested. Not yet verified whether every non-DFS channel behaves the same.
- travelmate works on both bands. Before enabling it, remove the STA vif and the
  wwan interface that ship in this build:

      uci delete wireless.wifinet4      # or wifinet3 on radio0
      uci delete network.wwan
      uci commit

  travelmate then creates its own trm_uplink/trm_wwan. If the pre-configured
  STA is left in place, netifd and travelmate fight over the same radio and the
  link keeps being torn down.
- A WPA3 client on the 5 GHz AP does not connect (upstream V5 known issue):
  the 5 GHz firmware drops the AP's SAE reply while the 2.4 GHz firmware
  passes it on. WPA2 clients on 5 GHz are fine. This affects the AP side, not
  the WPA3 uplink fix above.
- AP and STA must never share one radio with different channel widths. Since v7
  the driver refuses to merge two vifs that do not have the same width, so a
  mixed setup keeps working at HT40 instead of having the AP dragged into an
  80 MHz context.
- 2.4 GHz defaults to HT40 + noscan (300 Mbit/s PHY). A radio that is already
  configured keeps whatever width it has; a fresh install gets HT40.
- 2.4 GHz VHT is disabled too (8c6241b). This is a robustness fix, not a
  gate: without it the STA still associates, completes WPA and eventually
  gets a DHCP lease. What the enablement breaks is the low-band rate setup.
  The driver advertises VHT for the 2.4 GHz band, siwifi_send_me_config_req()
  forwards that to the LMAC as vht_supp, and the low-band firmware rejects
  the resulting rate configuration:

      lmac[0] rc_init: station_id=0 format_mod=4 ... max_bw=0
      lmac[0] lb:the value of mode (4) is not right

  (format_mod=4 is FORMATMOD_VHT, hal_desc.h; the string is inside the
  firmware binaries, tagged lb: in the log.) With the capability off the
  same line reports format_mod=2 (FORMATMOD_HT_MF) and the error is gone.
  Measured on an HT20 AP: 14-170 s to IPv4-up (median 24 s) with VHT
  advertised, < 1-7 s (median 2 s) without, 3/5 vs 6/6 HTTPS checks passing
  afterwards. Those
  await times are consistent with DHCP client retransmission backoff after
  lost exchanges, not with a hard link failure.
- iw dev phyX-staN link reports unreliable RX counters even while traffic
  flows; use /sys/class/net/*/statistics/.
- iw dev phyX-apN station dump used to be wrong on the AP side: `tx bitrate`
  always read the legacy lowest rate because siwifi_dump_station_info() filled
  txrate from stats.last_tx_rate_config, `tx retries` / `tx failed` were copied
  from the per-device counters, and a lookup for one MAC returned the first
  station in the list, so clients that had already left looked alive. v7 takes
  the v6 fixes for all three: real tx bitrate, per-station failure/retry
  counters and a lookup that only returns the station that was asked for.

## Flashing

- sysupgrade.tar  - from a running OpenWrt (LuCI -> Flash Firmware)
- factory.img     - U-Boot recovery only

NEVER flash mtd0-mtd3 (spl / u-boot / u-boot-env / factory).
factory holds the WiFi calibration and MAC addresses. Back it up first:

    dd if=/dev/mtd3ro of=/tmp/factory.bin
    scp root@<ip>:/tmp/factory.bin .

Keep GL.iNet U-Boot recovery (192.168.1.1 with reset held) available.

## Patches in this tree

`package/kernel/sf_smac/src` is upstream v6 (`b4e830c`) verbatim, so the list
below describes what the driver in this image does, not local edits on top of
V5. What the build adds around it: `MODPARAMS.sf16a18_fmac:=vht_5g=1` in the
package Makefile (upstream v6 already defaults the parameter to true; the
autoload line keeps it explicit in `/etc/modules.d/0-sf_smac`), the merged
wireless defaults in `99_gl-sft1200-wifi`, and the flow offload defaults
(software flowtable plus the HNAT engine) in `98_gl-sft1200-flow-offload`.

- package/kernel/sf_smac/.../siwifi_mod_params.c
  `vht_5g` (default on, writable), `dyn_edca` (default off: standard
  best-effort EDCA; the aggressive AIFSN 1 / CW 1-3 mode made the AP collide
  with its own clients' ACKs under upload load) and `ampdu_max_cnt_hb` /
  `ampdu_max_cnt_lb` (default 32, HT max 64). 2.4 GHz VHT stays disabled
  (8c6241b): the low-band firmware rejects the VHT rate setup
  (`lmac[0] lb:the value of mode (4) is not right`), HT40 is fine.

- package/kernel/sf_smac/.../fullmac/siwifi_main.c
  width check and ch_index bounds guard in check_vif_channel_same(): the
  firmware cannot run an AP and a STA at different widths on one LMAC, and
  moving the AP into an 80 MHz STA context made it stop beaconing. The merge
  no longer announces itself: `cfg80211_ch_switch_notify()` is skipped when
  the target chandef is identical to the one the vif already runs on, because
  the notification made hostapd re-apply the BSS (clients lost the cached PSK,
  beacons stopped). Station dump: real tx bitrate, per-station tx failed /
  retries, and a lookup that only returns the station that was asked for.

- package/kernel/sf_smac/.../siwifi_utils.c
  in-place chan_def resync when the firmware narrows the width; link the STA
  chanctx before connecting and stop leaking it; skip chanctx recovery while
  the STA has carrier; recover a missing chanctx from the firmware channel;
  keep the RX buffer offset so the IP header stays 4-byte aligned.

- package/kernel/sf_smac/.../siwifi_radar.c
  abort the CAC before a radar event, do not wait for the CAC work under
  cb_lock (deadlock with stopping the AP / restarting the firmware), zero the
  radar pattern detector counter on allocation.

- package/kernel/sf_smac/.../siwifi_factory_info.c, rf/rf_entry.c
  read the tx power calibration table and the XO trim from the `factory` mtd
  partition when the factory read module is not built in, and read the XO trim
  little endian (it used to be applied as 0).

- package/kernel/sf_smac/.../siwifi_msg_rx.c (V5)
  zero the external auth request and fix the AKM byte order, so WPA3/SAE
  uplinks work; warn when an 802.11r uplink needs ieee80211r.

- package/kernel/sf_smac/.../siwifi_msg_tx.c (V5)
  take the ME config caps from the band the radio actually drives.

- package/kernel/sf_smac/.../fullmac/siwifi_rx.c, siwifi_tx.c
  count rx on a STA vif against its AP; keep the A-MSDU subframe header word
  aligned and fix unaligned accesses in the data path.

- target/linux/siflower/files-6.12/drivers/net/ethernet/stmicro/stmmac/dwmac-sf19a2890-hnat.c
  (v8) hand routed IPv4 Wi-Fi flows to the HNAT engine through an ingress
  hook, and deliver offloaded frames for Wi-Fi clients straight to the radio
  netdev instead of letting the bridge VLAN tagger drop them when no LAN
  cable is present.

- target/linux/siflower/sf19a2890/base-files/usr/libexec/platform/packet-steering.sh,
  .../etc/hotplug.d/net/20-packet-steering (v8)
  steer eth0 RX to the Wi-Fi CPU (RPS mask 8) and AP RX to all CPUs, and
  reapply the masks when a wifi reload recreates the AP netdevs. Ported from
  scada extras (`418e42d`, `8720185`).

- target/linux/siflower/patches-6.12/040-net-stmmac-let-glue-drivers-ask-for-more-rx-headroom.patch,
  .../dwmac-sf19a2890.c (v8)
  let the glue driver request 192 extra bytes of RX headroom so the zero-copy
  siwifi path no longer copies every frame again (adapted from scada extras
  `c988ba8`).

- config/Config-kernel.in, configs/sft1200-25.12.config (v8)
  build the kernel with `-O2` (`KERNEL_CC_OPTIMIZE_FOR_PERFORMANCE`) for
  sf19a2890 (ported from scada extras `613b381`). No CPU overclock is
  included.

## Checking a rebuilt image on a device

    dmesg | grep 'lb:the value of mode'    # nothing after a 2.4 GHz association
    cat /sys/module/sf16a18_fmac/parameters/vht_5g   # Y (1, VHT80 default)
    cat /etc/modules.d/0-sf_smac           # ... sf16a18_fmac vht_5g=1
    iw phy phy0 info | grep VHT            # nothing: 2.4 GHz VHT is off
    iw phy phy1 info | grep VHT            # VHT Capabilities, 80 MHz
    iw dev phy1-sta0 link                  # 5 GHz uplink, 80 MHz, VHT-NSS2
    uci get wireless.radio1.htmode         # VHT80
    uci get firewall.@defaults[0].flow_offloading   # 1
    uci get firewall.@defaults[0].flow_offloading_hw # 1
    nft list flowtables | grep 'flags offload'      # flowtable is hardware-offloadable
    cat /sys/kernel/debug/sf19a2890-hnat            # in hw: nonzero after a download
    cat /sys/class/net/eth0/queues/rx-0/rps_cpus    # 8: eth0 RX steered to the Wi-Fi CPU
    grep 'tx copy expand' /sys/kernel/debug/ieee80211/phy1/siwifi/trx_stats # stays near zero
    iw dev phy1-ap0 station dump | grep 'tx bitrate'  # real rate, not 1.0 Mbit/s

For the DHCP path, follow the uplink coming up:

    logread -f | grep -i -e udhcpc -e dhcp # lease within a few seconds

If the low band regresses after flashing, the only commit that changes what
the driver sends to the firmware is the ME config band selection
(siwifi_msg_tx.c, siwifi_send_me_config_req()); `git revert` of that commit
returns the tree to the image that was released.

## Licence

GPL-2.0. The corresponding source for every released image is this
repository, including configs/sft1200-25.12.config.
