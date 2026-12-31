# wifi-dhcp-broadcast

Wi-Fi gets an address at the first try.

**Works on:** FuriPhone FLX1s. The values are for its Wi-Fi driver (interface `wlan0`). The patch does not depend on Android.

**Problem:** Wi-Fi accepts the password, but most attempts end without an address, on 2.4 and 5 GHz. DHCP answers that the router sends directly to the phone do not arrive before the phone has an address. Whether the driver or the router loses them is not known.

| | Without it | With it |
|---|---|---|
| Connecting | Most attempts end after 45 seconds without an address | An address after 1 to 8 seconds, at the first try |

The patch adds one file. NetworkManager then asks for answers by broadcast.

```diff
--- /dev/null
+++ b/etc/udev/rules.d/82-furios-patches-wifi-dhcp-broadcast.rules
@@ -0,0 +1,3 @@
+# Ask the router to answer DHCP by broadcast: direct replies do not reach this
+# phone before it has an address. Read by NetworkManager.
+ACTION!="remove", SUBSYSTEM=="net", KERNEL=="wlan0", ENV{ID_NET_DHCP_BROADCAST}="1"
```

## Install

The [menu](../README.md#install) installs it together with [wifi-first-with-vpn](../wifi-first-with-vpn/) as entry "Wi-Fi". Without the menu:

```sh
cd wifi-dhcp-broadcast
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

Then restart the phone; the script offers it. Do not trigger udev by hand for `wlan0` instead. On the test phone, a crash followed.

## Undo

```sh
sh patch.sh undo
```

This removes the file and needs the same restart. `sh patch.sh status` shows whether the patch is active.

## Limits

- Updates do not touch the file.

## Tests

| Version | FLX1s | PC |
|---|---|---|
| 1.0 | 2026-12-24, one restart, one router: address at the first try on 2.4 and 5 GHz | Syntax of the rule |
| `patch.sh` | `install` | `install`, `undo` (emulated) |

**Not tested:** other routers.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `network-manager` 1.58.1-1+furios0+git20261002002226.46b81fe.forky.production |

## For maintainers

NetworkManager reads the property `ID_NET_DHCP_BROADCAST` in `nm-device.c` when it starts DHCP. A rule like this could go into `usr/lib/udev/rules.d/` of [FuriLabs/adaptation-furiphone-radon@193c5f8](https://github.com/FuriLabs/adaptation-furiphone-radon/commit/193c5f8a46f8232c4f6a25293b6a87916fb4a670).
