# Telnet / root shell access (port 23)

The device exposes a telnet login on port 23. Per a comment left in
`/etc/rc` (see `firmware-dumps/etc-rc.sh`) by Monsoon's own developers:

```sh
########################################################################
# start telnet. ONLY for debug purposes! remove it in production version
########################################################################
```

...it was never actually removed, so it's live on every unit, including
brand-new/NOS (new-old-stock) hardware straight out of the box.

## Login prompt

The device identifies itself by hostname at the login prompt:

```
HAVAMONSOON login:
```

("HAVAMONSOON" appears to be a fixed/generic hostname — see `docs/open-questions.md`
regarding whether it's derived from the WiFi ESSID per `/etc/rc`'s
`hwconfigmng --wifi_essid` call, or just a static fallback.)

## Credentials

```
login:    root
password: QwertyU1
```

This is the factory-default root password confirmed working on brand-new,
never-configured hardware (a genuine NOS Platinum HD unit, straight out of
factory shrink-wrap). It is **not** the same thing as the `ADMIN_PASSWD`
(`0000` by default) found in `havasrv.cfg` — that's a separate 4-digit PIN
used by HAVA's own client protocol / the old Windows "HAVA Wizard" app, not
the Linux root login.

`/etc/passwd` contains the standard DES-crypt hash for this password (see
`firmware-dumps/etc-passwd.txt`) if you want to verify offline rather than
trust this doc.

## A basic telnet client (`nc`, raw `telnet`) may not work out of the box

The server does full telnet **option negotiation** before showing the login
prompt (`IAC DO TERMINAL-TYPE`, `TERMINAL-SPEED`, etc. — option codes
0x18, 0x20, 0x23, 0x27). Plain `nc` doesn't answer these, so the login prompt
never appears over a raw `nc` connection — it just looks like the connection
hangs or returns nothing useful. Use a real telnet client, or a script that
answers `WONT`/`DONT` to the negotiation requests. `python3 -m pexpect`
(spawning the system `telnet` binary) or Python's built-in `telnetlib`
(deprecated but present through 3.12) both work fine.

## What's on the other side

See `firmware-dumps/` for full captures:
- `directory-listings.txt` — `uname -a`, `ps aux`, and filesystem layout
- `etc-rc.sh` — the entire boot script
- `havasrv.cfg` — the live device configuration
- `havasrv-startup-log.txt` — `havasrv`'s own init/hardware-probe log

Summary: uClinux 2.4.31 on an Intel IXP425 ARM SoC, JFFS2 root/config
filesystem, VIXS video encoder chipset. No standard package manager, minimal
BusyBox-era userland (`id` isn't even present).
