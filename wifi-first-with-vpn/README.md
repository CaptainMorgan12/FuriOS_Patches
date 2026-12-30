# wifi-first-with-vpn

Wi-Fi is used before mobile data while a VPN is on.

**Applies to:** FuriOS with NetworkManager and systemd-resolved, on phones with Wi-Fi, mobile data and a VPN that takes all name lookups. Without a VPN the fault does not occur. Does not depend on Android.

**Problem:** Wi-Fi is connected, but everything goes over mobile data, the VPN included. It uses up the data plan without a notice.

**Is this phone affected?** With Wi-Fi, mobile data and the VPN on:

```sh
nmcli -f DEVICE,TYPE,IP4-CONNECTIVITY device
```

It is, if the line of the Wi-Fi says `limited` although it has internet.

**Cause:** NetworkManager tests every connection with one small web address. A VPN that takes all name lookups leaves none for the Wi-Fi, so this address is not found there and the Wi-Fi counts as "limited". NetworkManager then puts it behind mobile data.

**Change:** two new files.

| File | What it does |
|---|---|
| `/etc/NetworkManager/dispatcher.d/90-furios-patches-wifi-check` | Allows the lookup of this one address on Wi-Fi. Runs only when the network changes |
| `/etc/NetworkManager/conf.d/90-furios-patches-check-interval.conf` | NetworkManager tests every 90 seconds instead of every 5 minutes, so it notices sooner when a connection has no internet |

| Measured on the phone | Wi-Fi | Route of the Wi-Fi | Route of mobile data |
|---|---|---|---|
| Before | limited | 20600 | 1050 |
| After | full | 600 | 1050 |

The lower number is used first.

**What becomes visible outside the VPN:** the lookup of this one address, by the name server of the Wi-Fi. All other names stay with the VPN.

The complete change: [`wifi-first-with-vpn.patch`](patches/wifi-first-with-vpn.patch).

## Install

With the [menu](../README.md#install), entry "Wi-Fi" (together with [wifi-dhcp-broadcast](../wifi-dhcp-broadcast/)), or only this one:

```sh
cd wifi-first-with-vpn
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

No restart needed.

## Undo

```sh
sh patch.sh undo
```

Removes both files. The Wi-Fi in use keeps the setting until it disconnects.

## Limits

- VPN profiles with a negative `ipv4.dns-priority` shut out this exception too. The patch has no effect there (from the source of NetworkManager, not tried).
- The search domain that a router sends is not used while the patch is active. Short names of devices at home, like `nas`, may need their full name.
- Only names over IPv4 name servers were tried.
- The test every 90 seconds uses a little data, on mobile data too.

## Environment

| | |
|---|---|
| Package | `network-manager` 1.58.1-1+furios0+git20261002002226.46b81fe.forky.production |
| VPN | one WireGuard profile that takes all name lookups |

**On the phone:** one FLX1s, FuriOS 14 forky, since 2026-12-29: active after a restart without any action, Wi-Fi first with mobile data and VPN on. This was the same script before one safeguard was added: it now sets the address only once if a VPN shuts it out.  
**On a PC:** the safeguard with simulated commands; `patch.sh` in an emulated FuriOS.  
**Not tested:** the change to mobile data when the Wi-Fi has no internet.

## For maintainers

`NMConnectivity` looks up the address with systemd-resolved on the link it tests. With `~.` on the VPN link, the answer for the Wi-Fi link is `NoNameServers`, logged as `LIMITED; resolve-error`, and 20000 is added to the metric of its route. Mobile data has no name server of its own on that phone, falls back to the system and passes. A fix in NetworkManager would be better than this script, for example not to rate a link by a lookup that the DNS settings do not allow.
