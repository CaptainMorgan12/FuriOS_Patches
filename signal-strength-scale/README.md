# signal-strength-scale

The signal bars show how good the LTE reception is.

**Works on:** FuriPhone FLX1s only, because the values are made for its modem.

**The problem:** the phone shows one bar, although LTE works well. It measures LTE reception with a scale that belongs to another kind of value (2G).

| | Without it | With it |
|---|---|---|
| Usable LTE reception (-102 dBm) | 18 %, one bar | 70 % |

**What the patch does:** it changes one line in `/etc/ofono/binder.d/radio-interface-binder.conf`.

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

With the [menu](../README.md#install), entry "Mobile signal" (together with [ofono2mm-signal-icon](../ofono2mm-signal-icon/)), or only this one:

```sh
cd signal-strength-scale
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

Then restart the phone; the script offers it.

## Undo

```sh
sh patch.sh undo
```

This puts the saved original back. Then restart the phone, as after the installation.

`sh patch.sh status` shows whether the patch is active.

## Environment

| | |
|---|---|
| Package | `adaptation-radon-configs` 1.5.1+git20261127221754.193c5f8.forky.production |
| Original `/etc/ofono/binder.d/radio-interface-binder.conf` | sha256 `ce2b566c2dad426d…` |
| Source | [FuriLabs/adaptation-furiphone-radon@193c5f8](https://github.com/FuriLabs/adaptation-furiphone-radon/commit/193c5f8a46f8232c4f6a25293b6a87916fb4a670) |
| Also used | ofono 1.29+git8-12 (45d1d49), ofono-binder-plugin 1.1.28-2 (d89ff56) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: one restart, values as above.  
**On a PC:** only the syntax of the file. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## Good to know

- Only the display changes. Reception stays the same.
- 2G and 3G use the same scale. Their bars now show too much.
- A FuriOS update keeps the patched version of the file, or asks if FuriLabs has changed it.
- If the version of the file on the phone is a different one, the script tries the change anyway and installs it only if every line fits. A warning is shown then.

## For maintainers

[FuriLabs/adaptation-furiphone-radon@193c5f8](https://github.com/FuriLabs/adaptation-furiphone-radon/commit/193c5f8a46f8232c4f6a25293b6a87916fb4a670), `etc/ofono/binder.d/radio-interface-binder.conf`, `signalStrengthRange`: the value fits RSSI, but the plugin applies it to RSRP. The range -113…-51 dBm belongs to RSSI (2G); ofono-binder-plugin uses it to convert RSRP (LTE).
