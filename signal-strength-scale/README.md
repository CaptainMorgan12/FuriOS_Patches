# signal-strength-scale

The signal bars show the quality of the LTE reception.

**Works on:** FuriPhone FLX1s only, because the values are made for its modem.

**Problem:** the phone shows one bar although LTE works well. It rates LTE reception with the scale of another kind of value (2G).

| | Without it | With it |
|---|---|---|
| Usable LTE reception (-102 dBm) | 18 %, one bar | 70 % |

The patch changes one line in `/etc/ofono/binder.d/radio-interface-binder.conf`:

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

The [menu](../README.md#install) installs it together with [ofono2mm-signal-icon](../ofono2mm-signal-icon/) as entry "Mobile signal". Without the menu:

```sh
cd signal-strength-scale
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

Then restart the phone; the script offers it.

## Undo

```sh
sh patch.sh undo
```

The original comes back with the same restart. `sh patch.sh status` shows whether the patch is active.

## Limits

- Only the display changes. The reception stays the same.
- 2G and 3G use the same scale, so their bars now show too much.
- A FuriOS update keeps the patched file, or asks if FuriLabs has changed it.
- Another version of the file is patched only if every line fits, with a warning.

## Tests

| Version | FLX1s | PC |
|---|---|---|
| 1.0 | 2026-12-24, one restart: values as in the table above | Syntax of the file |
| `patch.sh` | `install` | `install`, `undo` (emulated) |

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `adaptation-radon-configs` 1.5.1+git20261127221754.193c5f8.forky.production |
| Original `/etc/ofono/binder.d/radio-interface-binder.conf` | sha256 `ce2b566c2dad426d…` |
| Source | [FuriLabs/adaptation-furiphone-radon@193c5f8](https://github.com/FuriLabs/adaptation-furiphone-radon/commit/193c5f8a46f8232c4f6a25293b6a87916fb4a670) |
| Also used | ofono 1.29+git8-12 (45d1d49), ofono-binder-plugin 1.1.28-2 (d89ff56) |

## For maintainers

`signalStrengthRange` contains the range of RSSI (2G), -113 to -51 dBm. ofono-binder-plugin applies it to RSRP (LTE).
