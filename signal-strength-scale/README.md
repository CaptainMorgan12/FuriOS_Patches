# signal-strength-scale

Signal bars for LTE that match the real signal.

**Applies to:** FuriPhone FLX1s. Values are for the FLX1s modem (MediaTek radio configuration of FuriOS).

**Problem:** with a usable LTE signal the phone shows one bar.

**Cause:** ofono-binder-plugin converts the LTE value RSRP with the range -113…-51 dBm, which is the range of another value (RSSI, 2G).

**Change:** one line in `/etc/ofono/binder.d/radio-interface-binder.conf`.

**Before:** -102 dBm is shown as 18 %.  
**After:** -102 dBm is shown as 70 %.

Lines with `-` are the original, lines with `+` are the patched version.

```diff
--- a/etc/ofono/binder.d/radio-interface-binder.conf
+++ b/etc/ofono/binder.d/radio-interface-binder.conf
@@ -5,7 +5,7 @@ mmsDataProfileId=1001
 emptyPinQuery=false
 3GLTEHandover = false
 MaxNonDataMode = none
-signalStrengthRange=-113,-51
+signalStrengthRange=-130,-90
 
 [slot1]
 path = /ril_0
```

## Install

```sh
cd signal-strength-scale
sh patch.sh check      # looks whether it fits, changes nothing
sh patch.sh install
```

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

Then restart the phone; the script offers it.

## Undo

```sh
sh patch.sh undo
```

Puts the saved original back. Same restart as after the installation.

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `adaptation-radon-configs` 1.5.1+git20261127221754.193c5f8.forky.production |
| Original `/etc/ofono/binder.d/radio-interface-binder.conf` | sha256 `ce2b566c2dad426d…` |
| Source | [FuriLabs/adaptation-furiphone-radon@193c5f8](https://github.com/FuriLabs/adaptation-furiphone-radon/commit/193c5f8a46f8232c4f6a25293b6a87916fb4a670) |
| Also used | ofono 1.29+git8-12 (45d1d49), ofono-binder-plugin 1.1.28-2 (d89ff56) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: one restart, values as above.  
**On a PC:** only the syntax of the file. `patch.sh` itself has run only on a PC (emulated FuriOS).

## Notes

- Display only, reception does not change.
- 2G and 3G use the same range and read too high now.
- Another version of the file: the script tries the diff and installs it only if every line fits, with a warning.
- The file is a configuration file: an update keeps your version, or asks if FuriLabs changed it.

**For maintainers:** [FuriLabs/adaptation-furiphone-radon@193c5f8](https://github.com/FuriLabs/adaptation-furiphone-radon/commit/193c5f8a46f8232c4f6a25293b6a87916fb4a670), `etc/ofono/binder.d/radio-interface-binder.conf`, `signalStrengthRange`: the value fits RSSI, but the plugin applies it to RSRP.
