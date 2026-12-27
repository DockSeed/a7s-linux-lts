<!--
SPDX-License-Identifier: GPL-2.0-only OR MIT
-->
# Changelog

All notable changes to this recipe are listed here, one section per release.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

A tag is named `v<kernel version>-T<n>` for a test build or
`v<kernel version>-R<n>` for a release, for example `v6.18.59-R1`: the Linux
stable version the recipe builds, a letter and a counter that restarts at 1 with
each new kernel version. Pushing such a tag builds it; the text of the draft
release on GitHub is the section below with the same version (for a test tag it
may be short).

## [6.18.71-R1] - 2026-12-27

The recipe of 6.18.70-R2 on Linux 6.18.71; the kernel configuration and the
device tree are the same.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Added

- `sudo a7s-kernel-update --clean` removes the kernels that are no longer needed,
  after listing them and asking. The running kernel and the ones for the normal
  start and for safe mode stay. An update still removes nothing; it now says when
  there are old kernels. `scripts/test-kernel-update.sh` tests it without a board.

### Changed

- Linux 6.18.71 (longterm) as the base, up from 6.18.70, with the fixes of
  [6.18.71](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.71).
- `pmdomain-sunxi-pck600-set-pd-pck` dropped: stable carries the same fix
  (upstream 1f72ce5236be, 6.18.71 d2ba8fb1c283).
- `pmdomain-sunxi-pck600-add-a733-support` and
  `pmdomain-sunxi-pck600-read-the-boot-state` regenerated: 6.18.71 brings
  upstream b462a227d854 (stable cc48e3077726), which keeps the name and the flags
  of each power domain in one table. The A733 domains are now listed that way,
  without flags of their own. What the driver does on the A733 is the same.
- The other 279 patches are unchanged. The whole series (281 patches) applies
  at fuzz 0 without offsets.
- `make a7s_defconfig && make savedefconfig` gives the same `config` as before,
  apart from the header comment, which names the new version (checked natively
  on arm64 without pahole, where only `CONFIG_DEBUG_INFO_BTF=y` drops out).

## [6.18.70-R2] - 2026-12-23

The recipe of 6.18.70-R1 with two fixes for errors on the SD card and eMMC; the
kernel configuration and the device tree are the same.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Fixed

- SD card and eMMC: the driver now reads the card's response to the stop command that the
  controller sends by itself after a multi-block transfer. Before, an error
  the card reported there went unnoticed. A read is then repeated; after a
  write the kernel asks the card how much was written. Checked on the SD card
  with an error bit set by a test patch, not with a failing card and not on eMMC.
- One failed transfer no longer leaves later ones at one block at a time until
  the next boot (mainline commit dac0fab3a9dd, by Jonathan Schmid).

### Known limits

- With the software queue, which this kernel uses for the SD card and eMMC, the
  kernel does not ask the card for its status after a write. An error the card
  finds only after its response to the stop command is not tied to that write.

## [6.18.70-R1] - 2026-12-21

The recipe of 6.18.67-R1 on Linux 6.18.70; the kernel configuration and the
device tree are the same.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Changed

- Linux 6.18.70 (longterm) as the base, up from 6.18.67, with the fixes of the
  stable releases 6.18.68, 6.18.69 and 6.18.70
  ([ChangeLog-6.18.68](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.68),
  [ChangeLog-6.18.69](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.69),
  [ChangeLog-6.18.70](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.70)).
  Among them four fixes to the PowerVR driver (`pvr_hwrt.c`, `pvr_hwrt.h`,
  `pvr_power.c`, `pvr_rogue_fwif_client.h`), which merge into the carried
  mainline driver unchanged.
- Six CVE fixes dropped, because stable carries the same upstream commits:
  `mm-fix-deferred-split-queue-races-during-migration` (upstream 3bac01168982,
  in 6.18.68 as 53f7a0590b55),
  `bpf-use-array-map-meta-equal-for-percpu-array-inner-map-replacement`
  (593980175389, 6.18.68 babcfa733e53),
  `bpf-reject-non-negative-offsets-in-stack-slot-obj-get-spi` (79a9172f3ab4,
  6.18.69 a002bcb5fe01),
  `nvme-fix-command-effects-log-lifetime-for-multipath-heads` (72ece656abd4,
  6.18.69 d7d2da42beea),
  `btrfs-don-t-stash-io-uring-encoded-data-across-eagain` (51562a8cb116,
  6.18.69 49b11d2d3289) and
  `cgroup-cpuset-don-t-access-cpuset-cgrp-subsys-root-in-is-in-v2-mode`
  (e06b678e3b4e, 6.18.69 e822bf74a5a6). For nvme and cpuset stable placed the
  new struct member and the new static variable elsewhere, so a three-way
  merge of our patch would have declared them twice; both are dropped as a
  whole.
- `mmc-sunxi-stop-the-card-before-tearing-the-data-engine-down` regenerated:
  6.18.69 brings upstream 14dbf08fd849 `mmc: sunxi: Report manual stop errors
  correctly` (stable 03cad70328a0). A failed manual stop now sets
  `req->stop->error = -ETIMEDOUT` instead of writing it into `resp[0]`, and a
  successful one clears the provisional error. Our patch keeps its early
  `return false` on failure and takes over both changes; only one hunk of the
  patch differs. After the series, `drivers/mmc/host/sunxi-mmc.c` differs
  from the 6.18.67 build by exactly these two changes.
- 41 patches only had their hunks moved by stable, so only the line numbers of
  155 hunk headers are updated, not the patched code: 27 of the `soc/mmc`
  series, `arm64-dts-a733-emmc-declare-the-soldered-card`, six of
  `soc/gpu` (`drm-imagination-*`), backports
  `drm-imagination-carry-the-mainline-driver`,
  `net-stmmac-move-msi-data-out-of-struct-stmmac_priv`,
  `usb-misc-onboard_dev-add-wch-ch334-usb2.0-hub-1a86-8091` and
  `pci-err-reset-root-ports-platform-specific`; our
  `net-stmmac-retry-a-failed-rx-refill-from-a-timer` and
  `usb-misc-onboard_usb_dev-add-the-aicsemi-aic8800d80`; CVE fix
  `perf-core-fill-branch-entries-with-a-single-assignment`. The whole series
  (280 patches) now applies at fuzz 0 without offsets.
- `make a7s_defconfig && make savedefconfig` gives the same `config` as before,
  apart from the header comment, which names the new version (checked natively
  on arm64 without pahole, where only `CONFIG_DEBUG_INFO_BTF=y` drops out).

## [6.18.67-R1] - 2026-12-07

The recipe of 6.18.66-R1 on Linux 6.18.67; the kernel configuration and the
device tree are the same.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Changed

- Linux 6.18.67 (longterm) as the base, up from 6.18.66, with the fixes of that
  stable release
  ([ChangeLog-6.18.67](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.67)).
- One CVE fix dropped, because 6.18.67 carries it:
  `net-sched-codel-bound-the-dropping-loop-per-dequeue-call` (upstream
  7f4a5ec6258f, in 6.18.67 as ed745a8f0c8a). Stable's hunks for
  `include/net/codel.h` and `include/net/codel_impl.h` are the same as ours,
  line for line, so the patch applied in reverse.
- `drm-imagination-carry-the-mainline-driver` regenerated: 6.18.67 backports
  mainline 2224d6642136 `drm/imagination: Set scheduler timeout period higher
  than Firmware timeout` (`SCHED_TIMEOUT_PERIOD` and the scheduler timeout in
  `pvr_queue.c`), which the carry already has. The patch no longer adds those two
  lines; only its `pvr_queue.c` section changed, and the text names the
  backport. The directory `drivers/gpu/drm/imagination/` after the series is
  byte for byte the one of 6.18.66.
- Nine patches only had their hunks moved by stable, so only the line numbers
  of 23 hunk headers are updated, not the patched code: backport
  `net-stmmac-move-msi-data-out-of-struct-stmmac_priv`; our
  `net-stmmac-retry-a-failed-rx-refill-from-a-timer` and
  `bluetooth-btusb-request-the-reset-gpio-only-where-a-handler-uses-it`; CVE
  fixes `mm-fix-deferred-split-queue-races-during-migration`,
  `perf-core-fill-branch-entries-with-a-single-assignment`,
  `smb-client-fix-stale-page-cache-in-insert-collapse-range`,
  `nvme-fix-command-effects-log-lifetime-for-multipath-heads`,
  `btrfs-don-t-stash-io-uring-encoded-data-across-eagain` and
  `cgroup-cpuset-don-t-access-cpuset-cgrp-subsys-root-in-is-in-v2-mode`. The
  whole series (286 patches) now applies at fuzz 0 without offsets, and the
  patched tree is the same as before the stable update (apart from the stable
  changes themselves).
- `make a7s_defconfig && make savedefconfig` gives the same `config` as on
  6.18.66 (compared in the same environment, apart from the header comment, which
  names the new version).

## [6.18.66-R1] - 2026-12-01

The recipe of 6.18.65-R2 on Linux 6.18.66, with PPI partitions for the two
PMU types and corrected watchdog texts.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Changed

- Linux 6.18.66 (longterm) as the base, up from 6.18.65, with the fixes of that
  stable release
  ([ChangeLog-6.18.66](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.66)).
- Three CVE fixes dropped, because 6.18.66 carries them (each found in its
  ChangeLog by the upstream commit):
  `net-bridge-vlan-fix-bugs-caused-by-switchdev-deletion-errors` (2842ce397dd0),
  `net-ipv6-keep-room-for-the-mac-header-in-dst-dev-overhead` (87cd6b717e40) and
  `net-always-dissect-gso-packets-in-virtio-net-hdr-to-skb` (44378d02c5aa). The
  last one does not apply in reverse: stable fitted it to tun.c and
  virtio_net.c differently, the fix is the same commit.
- Two patches regenerated against the new base. `mmc-sunxi-set-the-dma-mask-from-the-descriptor-shift`:
  6.18.66 brings `mmc: sunxi: fix clock and runtime PM leaks on probe failure`
  (upstream e35e360bd668), which puts error labels into `sunxi_mmc_probe()`;
  only the context line after `dma_alloc_coherent()` changed. Our later exits
  from probe already jump to `error_free_dma` and so now also reach the new
  `error_disable_mmc`. `cgroup-cpuset-don-t-access-cpuset-cgrp-subsys-root-in-is-in-v2-mode`:
  6.18.66 removed `make_partition_invalid()` from the context of the first
  hunk; the changed lines are the same.
- Seventeen more patches only had their hunks moved by stable, so only the line
  numbers of those hunks are updated, not the patched code: our
  `mmc-sunxi-add-a733-emmc-hs400`, `mmc-sunxi-a733-hs400-data-strobe-delay-value`,
  `mmc-sunxi-a733-emmc-hardware-auto-cmd23`, `mmc-sunxi-a733-hardware-busy-wait`,
  `mmc-sunxi-a733-emmc-host-software-queue`,
  `arm64-dts-a733-emmc-declare-the-soldered-card`,
  `mmc-sunxi-a-landed-knob-for-the-hs400-data-strobe-delay`,
  `mmc-sunxi-stop-claiming-the-controller-cannot-do-enhanced-strobe`,
  `mmc-sunxi-bound-a-data-request-whose-completion-never-arrives`,
  `usb-dwc3-a733-set-lluctl-bit30-for-gen2`,
  `usb-dwc3-a733-program-lcsr-tx-deemph-for-gen2`,
  `net-stmmac-retry-a-failed-rx-refill-from-a-timer` and
  `mmc-sunxi-a733-no-emmc-ddr52-on-the-sd-slot-by-default`; backport
  `net-stmmac-move-msi-data-out-of-struct-stmmac_priv`; CVE fixes
  `perf-core-fill-branch-entries-with-a-single-assignment`,
  `bpf-reject-non-negative-offsets-in-stack-slot-obj-get-spi` and
  `nvme-fix-command-effects-log-lifetime-for-multipath-heads`. The whole
  series (287 patches) now applies at fuzz 0 without offsets, and the patched
  tree is the same as before the stable update (apart from the changes under
  Fixed).
- `make a7s_defconfig && make savedefconfig` gives the same `config` as on
  6.18.65 (compared in the same environment); only the header comment names the
  new version.

### Fixed

- PMU: the A55 and the A76 PMU claimed cpu0-7 each, because the GIC had no PPI
  partitions, and sampling on the A55 PMU delivered no samples. The GIC takes four interrupt cells now
  (`#interrupt-cells = <4>`, the fourth cell `0` for every GIC interrupt), has a
  `ppi-partitions` node (partition 0 cpu0-cpu5, partition 1 cpu6 and cpu7), and
  `pmu-a55` and `pmu-a76` name their partition in the fourth cell. Done in the
  patches that introduce and use the GIC interrupts, not as a patch on top: the
  device tree patches `arm64-dts-allwinner-add-A733-minimal-boot-dt` to
  `arm64-dts-a733-gpu-voltage-by-speed-bin` that carry GIC interrupts, or whose
  hunks moved, are regenerated (the fourth cell, hunk positions and
  context; `arm64-dts-a733-heterogeneous-pmu` also has a new description and
  the partitions).
  Not hardware-proven: the check is `perf record` on an A55 event with
  samples on cpu0-5.
- Watchdog texts: four patches said WDT_CFG bit 8 = 0 selects RTC_32K, as UM
  8.3.6.5 does. On silicon the 32k source is at bit 8 = 1; bit 8 = 0 (the reset
  default) counts at ~31.25 kHz from a source not identified, neither of the
  two the UM names (measured on WDT0). On WDT0 the
  nominal 16 s interval is 16.38 s. Comments and patch text only: the device
  tree is the same.

## [6.18.65-R2] - 2026-11-24

The recipe of 6.18.65-R1 with corrected copyright and licence notices; the
kernel itself does not change.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Changed

- Copyright: the files added by the A733 clk, pinctrl and pwm patches say
  `Copyright (c) 2026 DockSeed`, like the others. The thermal patch quotes the
  copyright lines of the Allwinner driver that `sun60i_a733_ths_calibrate()` is
  derived from. The Maxio PHY driver has a comment saying that its SPDX line is
  ours, read from `MODULE_LICENSE("GPL")`; the patch text no longer calls the
  driver a module (it is built in). Comments and patch text only: device tree and
  modules are the same as in 6.18.65-R1, and `Image` differs only in its
  build-id.
- The text of the GPU allowlist patch names what the driver reads from the
  firmware header and nothing else.
- `linux-image` and `linux-headers` carry a copyright file in the Debian
  machine-readable format that names the kernel tarball and the tag of this
  repository as the source. `a7s-kernel-hook` has a copyright file now.
- `a7s-aic8800-dkms`: the copyright file has its own entry for the ISC-licensed
  radar code (`rwnx_radar.c`, `rwnx_radar.h`), adapted from the ath driver of
  the kernel.
- README: the sentence on who the project is not affiliated with names
  Imagination Technologies.

### Known limits

- As in 6.18.65-R1.

## [6.18.65-R1] - 2026-11-24

The recipe of 6.18.64-R3 on Linux 6.18.65.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Changed

- Linux 6.18.65 (longterm) as the base, up from 6.18.64, with the fixes of that
  stable release
  ([ChangeLog-6.18.65](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.65)).
- 6.18.65 carries none of the CVE fixes and none of the backports in
  `kernel/6.18/patches/backport/`, so all stay.
- Eleven patches regenerated against the new base, because stable changed the
  surrounding lines: only hunk offsets differ, not the patched code. Backports
  `dt-bindings-vendor-prefixes-add-hynetek` and
  `net-stmmac-move-msi-data-out-of-struct-stmmac_priv`; our
  `net-stmmac-retry-a-failed-rx-refill-from-a-timer`,
  `bluetooth-btusb-request-the-reset-gpio-only-where-a-handler-uses-it` and
  `dmaengine-sun6i-a733-per-channel-interrupts-and-pause-bit`; CVE fixes
  `mm-fix-deferred-split-queue-races-during-migration`,
  `net-bridge-vlan-fix-bugs-caused-by-switchdev-deletion-errors`,
  `net-always-dissect-gso-packets-in-virtio-net-hdr-to-skb`,
  `nvme-fix-command-effects-log-lifetime-for-multipath-heads`,
  `btrfs-don-t-stash-io-uring-encoded-data-across-eagain` and
  `cgroup-cpuset-don-t-access-cpuset-cgrp-subsys-root-in-is-in-v2-mode`.
  The rest of the series applies unchanged at fuzz 0 without offsets.
- `kernel/6.18/config` is written again in minimal form, as
  `make savedefconfig` gives it: `PM_DEVFREQ` is left out because the GPU
  driver selects it, `NETCONSOLE` moves. The built configuration is the same.

### Known limits

- As in 6.18.64-R3.

## [6.18.64-R3] - 2026-11-21

The recipe of 6.18.64-R2 with a GPU clock that rises at lower load and two
fixes for GPU clock changes during resume and reset.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Changed

- GPU: the clock rises with less load. simple_ondemand now goes to the highest
  rate above 45 % load (was 90 %) and keeps the rate down to 40 % (was 85 %),
  the values panfrost and panthor use. A program that submits a job and waits
  for it kept the GPU about 88 % busy and so stayed at 400 MHz: a 3 MB texture
  upload took 15.7 ms instead of 6.6 ms at 1008 MHz.

### Fixed

- GPU: a clock change made while the GPU was still resuming, or while a reset
  that had just restarted the firmware still held it, did not reach the
  firmware. The firmware kept converting job timestamps with the old rate until
  the next refresh, and kept the old rate until the next change. The watchdog
  now passes such a change on.

### Known limits

- GPU timestamp buffers: the 4 MiB are per device, not per client; one client
  can take them all, and the others get `-ENOSPC`.
- GPU: a GPU supply or speed-bin cell that is not ready yet (`-EPROBE_DEFER`)
  defers the GPU's probe instead of leaving it at a fixed clock.
- Suspend to idle for 20 s resets the board; 8 s resumes fine. The limit in
  between is not measured. Not checked with earlier releases.

## [6.18.64-R2] - 2026-11-19

The recipe of 6.18.64-R1 with GPU DVFS and GPU job timestamps, tested on a
speed bin 5 board and, with throttling under real heat, on a speed bin 4 board.
`sudo a7s-kernel-update` on a board with an earlier release installs this one.

### Changed

- The GPU scales its clock and VDD-GPU with its load instead of running fixed
  at 1008 MHz / 960 mV: 400, 600, 800 and 1008 MHz, each a source of the GPU
  clock's mux, chosen by the `simple_ondemand` devfreq governor
  (`/sys/class/devfreq/1800000.gpu`) from the firmware's utilisation data
  (ACTIVE over IDLE + ACTIVE + BLOCKED). The voltage follows the die's speed
  bin (fuse word 0x4c, bits 15:8), the column the vendor ships for that bin;
  a die without a known bin gets the vendor's default column.
  `echo performance > /sys/class/devfreq/1800000.gpu/governor` keeps it at
  1008 MHz as before. Every rate change publishes a new timer correlation
  entry for the firmware's timestamps.
- The GPU starts at 600 MHz; DCDC4 (VDD-GPU) has a window instead of a fixed
  960 mV.
- The A733 CCU sets GPU0_CLK through its mux only
  (`clk-sunxi-ng-a733-move-the-gpu-clock-by-its-mux-only`): the divider keeps
  only /1, so no masked rate such as 504 MHz can become an operating point,
  and a rate request no longer reaches PLL_GPU0.
- The img,powervr-rogue binding allows an OPP table, power-supply,
  #cooling-cells and a speed-bin nvmem cell
  (`dt-bindings-gpu-img-powervr-rogue-opp-table-supply-and-cooling-cells`,
  `dt-bindings-gpu-img-powervr-rogue-speed-bin-nvmem-cell`).

### Added

- Thermal: the GPU zone throttles the GPU from 90 C (a devfreq cooling
  device). The other zones are unchanged.
- `CONFIG_DEVFREQ_THERMAL`, and the devfreq governors `simple_ondemand`,
  `performance` and `userspace` built in.
- GPU job timestamps: the driver publishes the timer correlation the
  firmware converts its timer with, on CLOCK_MONOTONIC_RAW, after every
  firmware boot and every 2 s while the GPU runs
  (`drm-imagination-publish-the-timer-correlation-on-monotonic-raw`,
  `drm-imagination-refresh-the-timer-correlation-while-the-gpu-runs`), and a
  uAPI of our own lets userspace have the firmware write a timestamp before and
  after a job (`drm-imagination-firmware-timestamps-around-jobs`: query
  `DRM_PVR_DEV_QUERY_TIMESTAMP_INFO_GET`, buffer flag `DRM_PVR_BO_FW_TIMESTAMPS`,
  fields at the end of `struct drm_pvr_job`). Reported only for the BXM-4-64
  MC1 with firmware 1.1, where it was measured. Mainline does not have this
  uAPI; a userspace that does not use it sees no change.

## [6.18.64-R1] - 2026-11-19

The recipe of 6.18.63-R2 on Linux 6.18.64, with the A733 USB host fix and the
new WLAN driver (tested as 6.18.63-T1 and -T2). `sudo a7s-kernel-update` on a
board with an earlier release installs this one. Run it twice there: the
command of the earlier release installs the kernel with the board's old WLAN
driver, the second run installs `a7s-aic8800-dkms`.

### Added

- `a7s-aic8800-dkms`, the WLAN/BT driver source for DKMS, is a release
  file. `a7s-kernel-update` installs it before the kernel packages, so a
  board gets a new driver without a new image. It links
  `/usr/lib/firmware/aic8800_fw/USB/aic8800D80`, where the `-11` driver opens
  the firmware, to `/usr/lib/firmware/aic8800D80`.

### Fixed

- USB host on the A733: the HCI interface register selects AHB INCR16 bursts
  instead of INCR8, as the vendor kernel does for this SoC
  (`phy-sun4i-usb-use-incr16-bursts-on-the-a733`). With INCR8 the AIC8800
  WLAN on USB1 stopped under memory load from a second bus master; the
  register reads `0x0b01` instead of `0x0701`. The binding gains the A733
  compatible the device tree already uses
  (`dt-bindings-phy-sun50i-a64-usb-phy-add-the-a733`). Other SoCs are
  unchanged. Tested as `v6.18.63-T1`.
- aic8800: lengths and indexes from the device are checked before use (rx
  frames, A-MSDU subframes, firmware messages and their table indexes, scan
  results, association IEs, QoS TIDs), and the error paths of rx refill,
  bulk-in errors, tx drops and rx defragmentation no longer sleep in atomic
  context, leak or use freed memory (`out-of-tree/aic8800/README.md`). New
  counter `rx_bad_frame_drops`.

### Changed

- aic8800: patches from other projects are carried unchanged in
  `out-of-tree/aic8800/patches/upstream/` and applied before ours: the
  radxa-pkg/aic8800 pull requests 114 and 106 (below) and bnister's Bluetooth
  firmware upload fix. Feng Zhang's `fix-Lower-the-debugging-log-level` and Jiali
  Chen's `fix-usb-suspend-reboot-hang` come with Radxa's
  `debian/patches/series`. What we changed in them is a patch of our own on
  top. Feng Zhang's PCIe and SDIO hunks now apply too (not built). Our patch
  messages are shorter.
- aic8800: the source is Radxa's `5.0+git20260123.5f7be68d-11` as shipped
  (its `debian/patches/series`, with Feng Zhang's and Jiali Chen's patches),
  plus, in `patches/upstream/`, radxa-pkg/aic8800 pull requests 114 (16 of
  17) and 106 (1) and bnister's patch (1), unchanged.
  Seven of our patches and the compat patch are dropped, one is added. The
  counter `rx_unknown_msgs` is gone.
- Linux 6.18.64 (longterm) as the base, up from 6.18.63, with the fixes of that
  stable release
  ([ChangeLog-6.18.64](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.64)).
- 6.18.64 carries two of the CVE fixes, which are dropped:
  `smb-client-validate-the-data-area-in-smb2-read` and
  `smb-client-reject-short-session-setup-responses`.
- Two CVE fixes regenerated against the new base, because stable changed the
  surrounding lines: only hunk offsets differ, not the patched code.
  `mm-fix-deferred-split-queue-races-during-migration` and
  `nvme-fix-command-effects-log-lifetime-for-multipath-heads`. The rest of the
  series applies unchanged at fuzz 0 without offsets.
- None of the backports in `kernel/6.18/patches/backport/` is in 6.18.64, so
  all stay.

## [6.18.63-R2] - 2026-11-15

6.18.63-R1 with the `netconsole` module added; the patches, the configuration
otherwise and the dtb are unchanged. `sudo a7s-kernel-update` on a board with an
earlier release installs this one.

### Added

- `CONFIG_NETCONSOLE=m` (which selects `NETPOLL`): the `netconsole` module sends
  kernel log messages over UDP to another host
  (`modprobe netconsole netconsole=<src-port>@<src-ip>/<dev>,<tgt-port>@<tgt-ip>/<tgt-mac>`),
  to capture oops and panic output when no serial console is attached.

## [6.18.63-R1] - 2026-11-11

The recipe of 6.18.62-R1 on Linux 6.18.63, with fixes for 16 CVEs that
6.18.63 does not carry. Configuration and the packages are the same;
`sudo a7s-kernel-update` on a board with 6.18.62-R1 installs this release.

### Changed

- Linux 6.18.63 (longterm) as the base, up from 6.18.62, with the fixes of that
  stable release
  ([ChangeLog-6.18.63](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.63)).
- Three patches regenerated against the new base, because stable changed the
  surrounding lines of `btusb.c` and `pci.c`: only hunk offsets differ, not the
  patched code.
  `bluetooth-btusb-request-the-reset-gpio-only-where-a-handler-uses-it`,
  `pci-err-reset-root-ports-platform-specific` and
  `pci-host-common-link-down-handling-for-root-ports`. The rest of the series
  applies unchanged at fuzz 0 without offsets.
- None of the backports in `kernel/6.18/patches/backport/` is in 6.18.63, so
  all stay.

### Security

The kernel CVE team listed 106 CVEs as unfixed in 6.18.63 (vulns.git of
2026-11-10). This release:

- fixes 16 with patches in `kernel/6.18/patches/cve/`: CVE-2026-46017,
  CVE-2026-89632, CVE-2026-98125, CVE-2026-98285, CVE-2026-98376,
  CVE-2026-98427, CVE-2026-98444, CVE-2026-98551, CVE-2026-98570,
  CVE-2026-98599, CVE-2026-98814, CVE-2026-98954, CVE-2026-98960,
  CVE-2026-98972, CVE-2026-99272, CVE-2026-99275;
- is not affected by 61: for 49 the fixed code is not built, for 2 the fix
  leaves every built object byte-identical, 4 concern code that 6.18 does not
  have (CVE-2026-31710, CVE-2026-74342, CVE-2026-89772, CVE-2026-98983), and 6
  are not reachable with this configuration and device tree (CVE-2026-43042
  MPLS, CVE-2026-43174 io_uring zero-copy receive, CVE-2026-43326 sched_ext,
  CVE-2026-80899 erofs on-demand, CVE-2026-98124 fscache, CVE-2026-98288
  stmmac TSO; see `docs/kernel.md`, *CVE fixes*);
- leaves 29 open, whose fix needs a backport by hand and is expected from a
  later 6.18 stable release: CVE-2026-53091, CVE-2026-53106, CVE-2026-64160,
  CVE-2026-74314, CVE-2026-74354, CVE-2026-74533, CVE-2026-89584,
  CVE-2026-90237, CVE-2026-90256, CVE-2026-93044, CVE-2026-93270,
  CVE-2026-98118, CVE-2026-98153, CVE-2026-98284, CVE-2026-98318,
  CVE-2026-98558, CVE-2026-98589, CVE-2026-98628, CVE-2026-98747,
  CVE-2026-98788, CVE-2026-98789, CVE-2026-98799, CVE-2026-98800,
  CVE-2026-98813, CVE-2026-98815, CVE-2026-98816, CVE-2026-98818,
  CVE-2026-98869, CVE-2026-100073.

## [6.18.62-R1] - 2026-11-08

The recipe of 6.18.60-R2 on Linux 6.18.62. Configuration and the packages are
the same; `sudo a7s-kernel-update` on a board with 6.18.60-R2 installs this
release.

### Changed

- Linux 6.18.62 (longterm) as the base, up from 6.18.60, with the fixes of the
  two stable releases in between
  ([ChangeLog-6.18.61](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.61),
  [ChangeLog-6.18.62](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.62)).
- Six patches regenerated against the new base, because stable changed the
  surrounding lines of `stmmac_main.c`, `stmmac_platform.c`, `btusb.c`
  and `pci.c`: only hunk offsets differ, not the patched code.
  `net-stmmac-move-msi-data-out-of-struct-stmmac_priv`,
  `net-stmmac-platform-read-channels-irq`,
  `net-stmmac-retry-a-failed-rx-refill-from-a-timer`,
  `bluetooth-btusb-request-the-reset-gpio-only-where-a-handler-uses-it`,
  `pci-err-reset-root-ports-platform-specific` and
  `pci-host-common-link-down-handling-for-root-ports`. The rest of the series
  applies unchanged at fuzz 0 without offsets.
- None of the backports in `kernel/6.18/patches/backport/` is in 6.18.61 or
  6.18.62, so all stay.

## [6.18.60-R2] - 2026-11-01

The kernel of 6.18.60-R1 with one backport from mainline. Configuration and the
packages are the same; `sudo a7s-kernel-update` on a board with 6.18.60-R1
installs this release.

### Fixed

- A boot in which the pin controller is ready before the PMIC's regulators no
  longer logs `Error applying setting, reverse things back` for the devices
  whose pins wait for those supplies (PWM, UARTs, Ethernet); the devices probe
  again later as before. Backport of upstream commit 33d4feff673b
  ("pinctrl: core: use dev_err_probe() when applying state"), which is not in
  6.18.60.

## [6.18.60-R1] - 2026-11-01

The recipe of 6.18.59-R2 on the next longterm release of Linux. Configuration,
patch series and the packages are the same; `sudo a7s-kernel-update` on a board
with 6.18.59-R2 installs this release.

### Changed

- Linux 6.18.60 (longterm) as the base, up from 6.18.59, with the fixes of that
  stable release ([ChangeLog-6.18.60](https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-6.18.60)).
  The series applies unchanged at fuzz 0 without offsets.

## [6.18.59-R2] - 2026-10-31

The same kernel as 6.18.59-R1, plus the kernel update path first published
in 6.18.59-T5 and two clearer messages.

### Added

- `a7s-kernel-hook_<version>_all.deb`, a third package of the release: hooks
  in `/usr/share/kernel` that make a newly installed kernel the default entry of
  `/boot/extlinux/extlinux.conf` and the kernel that booted well the safe-mode
  entry of `extlinux-fallback.conf`, and that refuse to remove a kernel that either
  file boots, headers included. They change nothing for other kernels, in a chroot, in
  safe mode (but for making the safe-mode kernel the default again), before the
  boot has been confirmed as successful, or when the new kernel would have no WLAN
  driver (DKMS did not build it). See `docs/kernel.md`.
- `sudo a7s-kernel-update` (in the same package): installs the newest release,
  or the one named (`v6.18.60-R2`, or a published test build `v6.18.60-T1`), after
  checking the sha256 of the download. Run it when you want to update.
- Step `hook` (`./build.sh hook`), which builds that package without a kernel
  build; step `deb` runs it too.

### Fixed

- `a7s-kernel-update` names the missing package in a plain message instead of
  a search pattern when a release has no hook package (releases before
  `v6.18.59-R2`), and suggests running it without a tag when one was given.
- The kernel hook no longer says "another disk" on the first start after
  flashing, when the boot entries already name the disk the system runs from;
  it asks you to restart once and then run `dpkg-reconfigure`.

## [6.18.59-T5] - 2026-10-31

Test build.

### Added

- `a7s-kernel-hook_<version>_all.deb`, a third package of the release: hooks
  in `/usr/share/kernel` that make a newly installed kernel the default entry of
  `/boot/extlinux/extlinux.conf` and the kernel that booted well the safe-mode
  entry of `extlinux-fallback.conf`, and that refuse to remove a kernel that either
  file boots, headers included. They change nothing for other kernels, in a chroot, in
  safe mode (but for making the safe-mode kernel the default again), before the
  boot has been confirmed as successful, or when the new kernel would have no WLAN
  driver (DKMS did not build it). See `docs/kernel.md`.
- `sudo a7s-kernel-update` (in the same package): installs the newest release,
  or the one named (`v6.18.60-R2`, or a published test build `v6.18.60-T1`), after
  checking the sha256 of the download. Run it when you want to update.
- Step `hook` (`./build.sh hook`), which builds that package without a kernel
  build; step `deb` runs it too.

## [6.18.59-R1] - 2026-10-29

First release: the same recipe as the test build 6.18.59-T4; the sections
below list what it contains.

## [6.18.59-T4] - 2026-10-29

Test build.

### Fixed

- The A733 r-pinctrl leaves the withstand voltage of banks PL and PM as the
  boot chain set it; the boot no longer logs
  `Couldn't set bank PL I/O bias: -22`.

## [6.18.59-T3] - 2026-10-28

Test build.

### Added

- Device tree nodes for the on-board USB hub (WCH CH334F) and the AIC8800D80
  WiFi/Bluetooth module behind it: `onboard_usb_dev` (built as a module) owns
  the module's supply and its reset line. Backports of the CH334 binding and its
  `onboard_usb_dev` entry, a binding and an `onboard_usb_dev` entry for the
  AIC8800D80.
- Names for the I/O supplies of the remaining pin banks, from the schematic;
  bank PF sets its withstand mode together with its supply.

### Changed

- btusb requests the reset GPIO only for devices whose reset handler uses it.

### Fixed

- The AIC8800 drivers keep their data on their own USB interface instead of
  the USB device, whose driver data belongs to `onboard_usb_dev`. A disconnect
  of the module no longer ends in an oops.

## [6.18.59-T2] - 2026-10-28

Test build, the first one built by the release workflow on GitHub.

### Added

- Linux 6.18.59 (the stable tarball from cdn.kernel.org, sha256 pinned) with 257
  patches for the Allwinner A733 and the Radxa Cubie A7S: 15 backports, 221
  SoC patches (clocks, pin control, power domains, MMC, Ethernet, USB, PCIe,
  PWM, thermal, DVFS, display, GPU, IOMMU, DMA, audio, device tree) and 21 board
  device tree patches.
- Config for server use, as modules where Kconfig allows it: what Docker,
  containerd, Podman and Kubernetes need (bridge, veth, overlayfs, netfilter
  NAT, IPVS, VXLAN, cgroup controllers), KVM host support (vhost-net,
  vhost-vsock, macvtap), WireGuard, the NFS server, software RAID, device
  mapper (crypt, thin provisioning, snapshots), NBD, common USB network
  adapters, USB video and audio class, USB serial adapters, kTLS, BBR and CAKE.
- Config for security and tracing: AppArmor as the default LSM with Yama,
  Landlock and the BPF LSM; kernel hardening options; BTF including
  module BTF, the function tracer with fprobe, syscall tracepoints and tc BPF.
- A pwm-fan on header J7 as a cooling device of both CPU thermal zones.
- Release files, built by GitHub Actions from the tagged commit with
  `./build.sh` and attached to the release: the kernel as Debian packages
  (`linux-image-<release>` with the modules and device trees, and
  `linux-headers-<release>` for DKMS, named for the release so that a newer one
  installs beside an older one), `Image`, the device tree blob, `config`,
  `System.map`, `KERNEL-ID`, the module tree
  (`a7s-linux-lts-<release>-modules.tar.xz`), the unchanged kernel tarball and
  `SHA256SUMS`.
- `./build.sh deb` and `./build.sh package`, which make the Debian packages with
  the kernel's `bindeb-pkg` and assemble the release files from a finished
  build, and refuse a module without a GPL-compatible `MODULE_LICENSE`.
- `A7S_KERNEL_REVISION` (`r1`, `t1`): the revision of a tag, part of the kernel
  release (`6.18.59-r1`) and of the build identity.

### Not included

- The AIC8800 WLAN/BT driver is not part of the release files; the image
  recipe builds it from its pinned source.
