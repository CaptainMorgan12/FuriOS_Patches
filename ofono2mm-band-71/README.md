# ofono2mm-band-71

LTE band 71 (600 MHz), which is used in North America, can be switched on.

**Works on:** FuriOS on phones whose modem supports band 71, such as the FLX1s. Not tested on other systems that use FuriLabs' ofono2mm.

**The problem:** the modem supports band 71, but it is missing in FuriOS' list. So it is never switched on, and any change of the bands in the settings switches it off.

| | Without it | With it |
|---|---|---|
| Band 71 | Not listed and always off | Listed, and can be switched on |

**What the patch does:** it adds one line to `/usr/lib/ofono2mm/ofono2mm/types.py`. The band is switched on with `sh patch.sh enable`.

Lines with `-` are the original, lines with `+` are the patched version.

```diff
--- a/ofono2mm/types.py
+++ b/ofono2mm/types.py
@@ -267,6 +267,7 @@ _BANDS = [
     [MM_MODEM_BAND_EUTRAN_64, 12,          7],
     [MM_MODEM_BAND_EUTRAN_65, 19,          0],
     [MM_MODEM_BAND_EUTRAN_66, 19,          1],
+    [MM_MODEM_BAND_EUTRAN_71, 19,          6],
     # 5G
     [MM_MODEM_BAND_NGRAN_1,   23,          0],
     [MM_MODEM_BAND_NGRAN_2,   23,          1],
```

## Install

With the [menu](../README.md#install), option "Band 71" below "Mobile signal". It is never installed by `a`. Or:

```sh
cd ofono2mm-band-71
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

Then restart the phone (the script offers it), and switch the band on:

```sh
sh patch.sh enable
```

## Undo

```sh
sh patch.sh undo
```

This puts the saved original back. Restart the phone, as after the installation. A band 71 that is on stays on until any band is changed in Settings.

`sh patch.sh status` shows whether the patch is active.

## Environment

| | |
|---|---|
| Package | `ofono2mm` 1.9.1+git20261030202047.82d43ea.forky.production |
| Original `/usr/lib/ofono2mm/ofono2mm/types.py` | sha256 `96634b86c270c7b2…` |
| Source | [FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: after a restart the band is listed, then switched on with the call that `enable` uses. Still on after two more starts of the phone (2026-12-25).  
**On a PC:** `enable` with a stand-in for the modem service. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## Good to know

- It only helps where the network uses this band. The test phone stayed on band 66.
- `enable` switches band 71 on and keeps all other bands. The choice survives a restart.
- The phone's settings do not show band 71, because their own list ends at band 66. If any band is changed there, band 71 is switched off again. Run `enable` once more then.
- Mobile data can hang after a change of the bands. Switch it off and on once.
- An update of `ofono2mm` replaces the file. Run `status` after an update, then `install` again.
- If the version of the file on the phone is a different one, the script tries the change anyway and installs it only if every line fits. A warning is shown then.
- Works alone or together with [ofono2mm-signal-icon](../ofono2mm-signal-icon/), in any order.

## For maintainers

[FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e), `ofono2mm/types.py`, `_BANDS`: band 71 is missing (byte 19, bit 6 of the modem's mask). The list in gnome-control-center's `cc-wwan-bands-dialog.c` ends at band 66 as well. `enable` uses the same D-Bus call as Settings, `SetCurrentBands`.
