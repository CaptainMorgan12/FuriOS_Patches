# wifi-first-with-vpn

Wi-Fi is used before mobile data while a VPN is on.

**Works on:** FuriOS with NetworkManager and systemd-resolved, with a VPN that takes all name lookups. Without a VPN the fault does not occur. The patch does not depend on Android.

**Problem:** Wi-Fi is connected, but all traffic goes over mobile data, the VPN included. It uses up the data plan without a notice.

**Cause:** NetworkManager tests every connection with one web address. The VPN takes all name lookups, so Wi-Fi does not find this address. It then counts as "limited" and comes after mobile data.

| Measured on the phone | State of Wi-Fi | Metric of Wi-Fi | Metric of mobile data |
|---|---|---|---|
| Before | limited | 20600 | 1050 |
| After | full | 600 | 1050 |

The lower metric is used first. With Wi-Fi, mobile data and the VPN on, a phone is affected if this command shows `limited` for a Wi-Fi with internet:

```sh
nmcli -f DEVICE,TYPE,IP4-CONNECTIVITY device
```

The patch adds two files:

| File | Effect |
|---|---|
| `/etc/NetworkManager/dispatcher.d/90-furios-patches-wifi-check` | Allows the lookup of this one address over Wi-Fi. It runs only when the network changes |
| `/etc/NetworkManager/conf.d/90-furios-patches-check-interval.conf` | NetworkManager tests every 90 seconds instead of every 5 minutes and notices a lost connection sooner |

**Visible outside the VPN:** the name server of the Wi-Fi sees the lookup of this one address. All other names stay with the VPN.

## Install

The [menu](../README.md#install) installs it together with [wifi-dhcp-broadcast](../wifi-dhcp-broadcast/) as entry "Wi-Fi". Without the menu:

```sh
cd wifi-first-with-vpn
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

A restart is not needed.

## Undo

```sh
sh patch.sh undo
```

This removes both files. The Wi-Fi in use keeps the setting until it disconnects.

## Limits

- VPN profiles with a negative `ipv4.dns-priority` shut out this exception too, so the patch has no effect there. This follows from the source of NetworkManager and was not tried.
- The search domain of a router is not used while the patch is active. Short names of devices at home, like `nas`, may need their full name.
- The test every 90 seconds uses a little data, on mobile data too.

## Tests

| Version | FLX1s | PC |
|---|---|---|
| 1.0 | Since 2026-12-29: Wi-Fi first after a restart, with mobile data and VPN on | The last safeguard, with simulated commands |
| `patch.sh` | `install` | `install`, `undo` (emulated) |

The result on the phone is from the script before the last safeguard. With it, the address is set only once if a VPN shuts it out.

**Not tested:** the change to mobile data when the Wi-Fi has no internet, and name servers with IPv6.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `network-manager` 1.58.1-1+furios0+git20261002002226.46b81fe.forky.production |
| VPN | One WireGuard profile that takes all name lookups |

## For maintainers

- `NMConnectivity` looks up the address with systemd-resolved on the link it tests. With `~.` on the VPN link, the answer for the Wi-Fi link is `NoNameServers`, logged as `LIMITED; resolve-error`. NetworkManager then adds 20000 to the metric of its route.
- Mobile data has no name server of its own on that phone. It falls back to the system and passes.
- A better place for a fix is NetworkManager. It could stop rating a link by a lookup that the DNS settings do not allow.

The change is in [`wifi-first-with-vpn.patch`](patches/wifi-first-with-vpn.patch).
