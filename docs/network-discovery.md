# Finding the device on your network

The HAVA gets an IP over DHCP like any other device. To locate it:

```sh
# once you have a candidate IP, confirm it's alive
ping -c 3 <ip>

# check the MAC / vendor OUI
ip neigh show <ip>
arp -n <ip>
```

The MAC OUI `00:17:D4` belongs to **Monsoon Multimedia** — if you see that prefix,
you've found a HAVA (or another Monsoon product) on your LAN.

If you don't already know the IP, check your router's DHCP client list / connected
devices page, or scan the subnet with `nmap -sn <subnet>/24` and cross-reference
MAC OUIs.
