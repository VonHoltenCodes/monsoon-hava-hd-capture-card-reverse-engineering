# Open questions / not yet reverse engineered

Contributions welcome on any of these:

- **`TV_SOURCE` numeric mapping** — which value selects composite vs S-Video
  vs component vs (if present) tuner? Ours is set to `1` with nothing
  connected; we haven't yet tried sweeping values and observing behavior on
  each physical input.
- **`hwconfigmng` usage** — full `--help` / option list hasn't been captured
  yet. Likely the "correct" way to change `TV_SOURCE`/`TV_SYSTEM`/`VIDEO_SYSTEM`
  instead of hand-editing `havasrv.cfg` and restarting `havasrv`.
- **`/usr/local/etc/rc.in`** — referenced and sourced by `/etc/rc` but not
  yet pulled. This almost certainly defines the `LFN_HAVA` hook that actually
  launches `havasrv` on boot (see `docs/boot-process.md`), and may contain
  other product-specific setup worth documenting.
- **`TV_SYSTEM` vs `VIDEO_SYSTEM`** — both present in the config, both `0`
  on our unit, relationship/redundancy unconfirmed.
- **Hostname derivation** — `/etc/rc` derives the hostname from
  `hwconfigmng --wifi_essid` (falling back to `HAVA`), but our unit's telnet
  banner shows `HAVAMONSOON`. Is that a factory-set WiFi ESSID, or is there a
  different/additional hostname source?
- **`ETH_DHCPD`** — does this mean the device itself serves DHCP on the wired
  Ethernet port (in addition to/instead of its WiFi AP), or does it describe
  something else (e.g. how the Ethernet interface obtains its own address)?
  Worth confirming before assuming it's safe to leave on a network with an
  existing DHCP server.
- **Higher-resolution RTSP encode profile** — the default/idle stream is
  MPEG-4 ASP at 320x240. Given the "HD" branding and HD component *input*
  support, is there a higher-resolution output profile available, and if so,
  how is it enabled (bitrate flags on `havasrv` itself? a `TV_SOURCE`-adjacent
  config field? automatically triggered by detecting a higher-res component
  signal?).
- **Serial console / bootloader** — `ps aux` shows `/sbin/getty ttyS0 115200
  vt100`, implying a real physical UART header on the board in addition to
  network telnet. Pinout and header location not yet identified/photographed.
  `/etc/rc` also references an old-style **"FIS" partition**
  (`# Link to FIS directory partition is created only on old systems with
  monolitic RAM disk` — see `firmware-dumps/etc-rc.sh`), which is RedBoot
  terminology (Flash Image System), strongly suggesting **RedBoot** is the
  bootloader underneath. In theory this means the UART header is an
  interrupt-at-boot point for reflashing.

  **Do not actually try this if you want to keep the device working as a
  capture card.** The entire reason this box can capture video at all is
  Monsoon's proprietary `havasrv`/VIXS encoder driver stack (the i2c/tuner/DSP
  init sequence in `firmware-dumps/havasrv-startup-log.txt`) — there is no
  public driver for that video encoder anywhere, on any OS. Replacing the
  firmware with a generic distro (OpenWrt has historically had an `ixp4xx`
  target, so the CPU itself isn't unsupported) would produce a bare ARM Linux
  box with an Ethernet port and **zero video capture capability** — i.e. you'd
  brick its only useful function. This is purely a "how would it theoretically
  work" note, not a recommended project.
