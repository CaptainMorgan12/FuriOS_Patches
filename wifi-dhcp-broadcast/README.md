# wifi-dhcp-broadcast

WiFi gets its address at the first try.

**Applies to:** FuriPhone FLX1s. Values are for the FLX1s WiFi driver (interface `wlan0`). Does not depend on Android.

**Problem:** WiFi connects only after many tries, on 2.4 and 5 GHz. The password is accepted, then no address arrives.

**Cause:** DHCP answers that the router sends directly to the phone do not arrive before the phone has an address. Whether driver or router loses them is not known.

**Change:** one new file, `/etc/udev/rules.d/82-furios-patches-wifi-dhcp-broadcast.rules`. NetworkManager then asks for answers by broadcast.

**Before:** most attempts end after 45 seconds without an address.  
**After:** an address after 1 to 8 seconds at the first try.

Lines with `-` are the original, lines with `+` are the patched version.

```diff
--- /dev/null
+++ b/etc/udev/rules.d/82-furios-patches-wifi-dhcp-broadcast.rules
@@ -0,0 +1,3 @@
+# Ask the router to answer DHCP by broadcast: direct replies do not reach this
+# phone before it has an address. Read by NetworkManager.
+ACTION!="remove", SUBSYSTEM=="net", KERNEL=="wlan0", ENV{ID_NET_DHCP_BROADCAST}="1"
```

## Install

With the [menu](../README.md#install), entry "Wi-Fi" (together with [wifi-first-with-vpn](../wifi-first-with-vpn/)), or only this one:

```sh
cd wifi-dhcp-broadcast
sh patch.sh check      # looks whether it fits, changes nothing
sh patch.sh install
```

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

Then restart the phone; the script offers it. Do not trigger udev by hand for `wlan0` instead: on the test phone that was followed by a crash.

## Undo

```sh
sh patch.sh undo
```

Removes the file. Same restart as after the installation.

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `network-manager` 1.58.1-1+furios0+git20261002002226.46b81fe.forky.production |
| Reads the setting | NetworkManager, property `ID_NET_DHCP_BROADCAST` |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: one restart, address at the first try on 2.4 and 5 GHz.  
**On a PC:** only the syntax of the rule. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## Notes

- Tested with one router.
- Updates do not touch the file.

**For maintainers:** [FuriLabs/adaptation-furiphone-radon@193c5f8](https://github.com/FuriLabs/adaptation-furiphone-radon/commit/193c5f8a46f8232c4f6a25293b6a87916fb4a670): a rule like this could go into `usr/lib/udev/rules.d/`. NetworkManager reads the property in `nm-device.c` when it starts DHCP.
