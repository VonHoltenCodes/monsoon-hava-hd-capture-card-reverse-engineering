# Monsoon HAVA Platinum HD — reverse engineering notes

![HAVA Platinum HD, factory-sealed retail box](assets/hava-platinum-hd-box.jpeg)

Community notes on the **Monsoon Multimedia HAVA Platinum HD** (model
052507HP), a discontinued network-attached A/V capture/streaming appliance
from ~2007–2008. Monsoon Multimedia is long defunct and the official
"HAVA Wizard" client software / cloud relay service no longer works, but the
hardware itself is still fully usable as a plain LAN RTSP capture device once
you know how to talk to it — which is what this repo documents.

Everything here was found by probing a **brand-new, unopened/NOS unit**
straight out of factory shrink-wrap on a private home network, purely to get
it working as an analog-video-to-RTSP bridge for retro-computing capture
(including full BIOS/POST boot-sequence capture — see
[`docs/physical-connections.md`](docs/physical-connections.md)).

## Quick facts

| | |
|---|---|
| CPU/SoC | Intel IXP425 (ARM, armv5b) |
| OS | uClinux 2.4.31-uc0, JFFS2 root/config filesystem |
| Encoder | VIXS video encoder board |
| Streaming daemon | `havasrv` ver. 0.56.14 (custom RTSP server) |
| Network discovery | MAC OUI `00:17:D4` = Monsoon Multimedia |
| RTSP | `rtsp://<ip>:554/` — **UDP transport only**, TCP is broken |
| Telnet | port 23, login `HAVAMONSOON`, `root` / `QwertyU1` (factory default, confirmed on NOS hardware) |
| Video inputs | Composite, S-Video, Component (Y/Pb/Pr) — no digital/VGA input |

## Contents

- [`docs/network-discovery.md`](docs/network-discovery.md) — finding the device on your LAN
- [`docs/rtsp-streaming.md`](docs/rtsp-streaming.md) — pulling video/audio with ffmpeg/ffprobe, the UDP-vs-TCP gotcha
- [`docs/telnet-access.md`](docs/telnet-access.md) — root shell access, credentials, telnet negotiation quirks
- [`docs/config-reference.md`](docs/config-reference.md) — every field in `havasrv.cfg` explained
- [`docs/boot-process.md`](docs/boot-process.md) — annotated walkthrough of `/etc/rc`
- [`docs/physical-connections.md`](docs/physical-connections.md) — wiring a vintage PC for **full boot-to-desktop capture**, including why you need a scan converter and which kind
- [`docs/open-questions.md`](docs/open-questions.md) — what's not yet reverse engineered; contributions welcome
- [`firmware-dumps/`](firmware-dumps/) — raw captured files (`/etc/rc`, `/etc/passwd`, `havasrv.cfg`, boot logs, RTSP SDP response)

## Why the telnet password is published here

The root credential (`QwertyU1`) and this specific unit's config (including
its serial number and P2P keys) are published in full. Monsoon Multimedia has
been out of business for years, the cloud service these keys authenticate to
is dead, and the value of documenting the actual factory-default credential
for a fully abandoned, orphaned piece of hardware — for other owners of the
same dead product trying to get it working — outweighs any residual risk to a
service that no longer exists. If you found this because you own one of these
and got stuck, this should get you unstuck.

## Disclaimer

For personal, LAN-only, informational use on hardware you own. This is not
an attempt to revive Monsoon's cloud/remote-access service (which is
permanently offline), just to use the hardware you already own as a plain
local A/V capture device.

## Contributing

PRs welcome, especially on anything in `docs/open-questions.md`. If you have
a different HAVA model (Gold, Titanium HD, base HAVA, wireless variants) and
find things match or differ, please note the exact model/firmware version in
your PR.
