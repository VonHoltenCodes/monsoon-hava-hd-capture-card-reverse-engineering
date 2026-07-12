# `/config/havasrv.cfg` field reference

Live config lives at `/config/havasrv.cfg` (JFFS2, survives reboots). Factory
defaults are mirrored at `/config.default/havasrv.cfg` for recovery. A full
capture of our unit's live config is in `firmware-dumps/havasrv.cfg`.

| Field | Our unit's value | Meaning |
|---|---|---|
| `ADMIN_PASSWD` | `0000` | 4-digit PIN for the HAVA client protocol / old Windows "HAVA Wizard" app. **Not** the Linux root password (see `docs/telnet-access.md`). |
| `POWUSR_PASSWD` | *(empty)* | "Power user" PIN, unset by default. |
| `USER_PASSWD` | *(empty)* | Regular-user PIN, unset by default. |
| `IRB_TUNER_MAP` | `-1` | IR remote / tuner channel mapping. `-1` = disabled. The presence of this field plus the tuner-related i2c init messages in `havasrv-startup-log.txt` suggest the underlying board supports a TV tuner in some SKUs/configs, unused here. |
| `P2P_SERVER_IP` / `P2P_SERVER_PORT` | `66.226.77.110` / `1234` | Monsoon's cloud relay server for remote/WAN "watch your TV anywhere" access. **Long dead** — Monsoon Multimedia shut down years ago. Irrelevant for LAN-only capture use; don't waste time trying to get remote access working through official channels. |
| `EXTERNAL_PORT` | `56123` | Port the device tries to UPnP-forward on your router for the P2P feature above. Also irrelevant for LAN use, and you can safely leave UPnP off on your router regardless. |
| `TV_COUNTRY` | `1` | Region code, affects `TV_SYSTEM` interpretation. Exact enum not yet reverse engineered — see `docs/open-questions.md`. |
| `TV_SYSTEM` | `0` | Video system selector — believed to be NTSC/PAL, exact enum unconfirmed. |
| `VIDEO_SYSTEM` | `0` | Appears related to/redundant with `TV_SYSTEM`; relationship between the two not yet confirmed. |
| `TV_SOURCE` | `1` | **Input source selector** (composite / S-Video / component / tuner). This is the key field for switching physical inputs — exact numeric mapping not yet confirmed, see `docs/open-questions.md`. `hwconfigmng` (in `/usr/local/sbin/`) is likely the intended tool to change this rather than hand-editing the file. |
| `AP_DHCPD`, `AP_BRIDGE` | `ON` / `ON` | The device has its own 802.11 radio (MadWiFi driver, loaded via `/etc/ath_load.sh` in the boot script) and can act as its own WiFi AP/bridge with its own DHCP range. Unused if you've plugged it into wired Ethernet, per this repo's setup. |
| `AP_DHCPD_FIRST_IP` / `_LAST_IP` | `192.168.123.100`–`.200` | DHCP range handed out by the device's own WiFi AP, if enabled. |
| `ETH_DHCPD` | `ON` | Unclear whether this means the device *runs* a DHCP server on its wired Ethernet port too, or just describes how it *obtains* its own address. Not yet confirmed — see `docs/open-questions.md`. |
| `ETH_DHCPD_FIRST_IP` / `_LAST_IP` | `192.168.1.10`–`.154` | Associated DHCP range, if the above does mean the device serves DHCP on Ethernet. |
| `HAVA_SN` | *(device-specific)* | Serial number, printed on a label on the unit too. |
| `HAVA_ID` / `HAVA_KEY` | *(device-specific)* | Cryptographic identifiers used to authenticate to the dead P2P relay server. Irrelevant to LAN operation. We're publishing this specific unit's values as found for full transparency/reproducibility, but they have no known use now that the relay is offline. |

## Where this came from

Running `havasrv --help` prints the entire parsed config as a side effect
before complaining about the unrecognized flag (full output in
`firmware-dumps/havasrv-startup-log.txt`) — a handy way to dump the live
config without needing `cat` access to the (root-only, `-rw-------`)
`havasrv.cfg` file directly, if your login has fewer privileges than `root`.
