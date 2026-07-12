# Boot process notes

Full script: `firmware-dumps/etc-rc.sh`. This is a single monolithic
`/etc/rc` (classic uClinux/BusyBox style — there is no `/etc/init.d`).
Roughly, in order:

1. Load `gpio_drv`, `led_drv`, `watchdog_drv` kernel modules.
2. Mount `/proc`, `/tmp` (tmpfs), set up `/var/*` working directories.
3. Detect root filesystem type (CRAMFS / JFFS2 / RAMDISK) and remount
   read-write as appropriate.
4. Create `/tmp/dev` symlinks to MTD flash partitions (`local`, `sysconfig`,
   `hwconfig`).
5. Mount `/config` from the `sysconfig` MTD partition (JFFS2) — this is
   where `havasrv.cfg` and friends live.
6. Source `/usr/local/etc/rc.in` if present — this is where the
   product-specific hooks (`LFN_HAVA`, `LFN_NETUP`, etc.) actually get
   defined; the base `/etc/rc` calls them as no-ops (`rc=127`) if undefined.
   **We have not yet pulled `/usr/local/etc/rc.in` itself** — see
   `docs/open-questions.md`, it likely contains the actual `havasrv` launch
   invocation.
7. Set hostname from `hwconfigmng --wifi_essid` (falls back to `HAVA` if
   empty) — worth noting the telnet login banner shows `HAVAMONSOON`
   specifically, so either the WiFi ESSID was factory-set to `MONSOON`, or
   there's a different hostname source we haven't traced.
8. Start `syslogd`.
9. Load the MadWiFi driver (`/etc/ath_load.sh`) and `ixp425_eth` (wired
   Ethernet).
10. Bring up networking (`/etc/rc.netup`).
11. **Start `inetd`** (which is what serves telnet) — explicitly marked
    `"ONLY for debug purposes! remove it in production version"` and never
    actually removed. See `docs/telnet-access.md`.
12. Print version banner, log it via `logger`.
13. Attempt to start hava via the `LFN_HAVA` hook; if that's undefined
    (`rc=127`), stop the watchdog and instead run `havarep -d` (an update /
    recovery daemon) — implying `LFN_HAVA` (defined in `rc.in`) is what
    actually launches `havasrv` on a properly provisioned unit.

## Practical takeaway for capture workflows

Empirically (see `docs/rtsp-streaming.md`), `havasrv` is already running and
serving RTSP the moment the device is reachable on the network — well before
any client ever connects, and with no video signal present on any input.
There's no observed "cold start" delay tied to client connection. For
capturing a time-critical boot sequence from another device plugged into
this capture card, the ordering that matters is on *your* side: start your
RTSP recording client, *then* power on the machine you're capturing.
