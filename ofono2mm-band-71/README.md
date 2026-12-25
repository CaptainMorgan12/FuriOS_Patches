# ofono2mm-band-71

Makes LTE band 71 (600 MHz, North America) available.

**Applies to:** FuriOS with FuriLabs' ofono2mm and a modem with band 71, like the FLX1s. Not tested outside FuriOS; may apply to other systems that use FuriLabs' ofono2mm.

**Problem:** the modem supports band 71, but FuriOS never switches it on, and any change of the bands in Settings switches it off.

**Cause:** the band is missing in ofono2mm's table.

**Change:** one line in `/usr/lib/ofono2mm/ofono2mm/types.py`.

**Before:** band 71 is not listed and always off.  
**After:** it is listed as supported and can be switched on.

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

```sh
cd ofono2mm-band-71
sh patch.sh check      # looks whether it fits, changes nothing
sh patch.sh install
```

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

Then restart the phone (the script offers it), and switch the band on:

```sh
sh patch.sh enable
```

## Undo

```sh
sh patch.sh undo
```

Puts the saved original back. Restart the phone as after the installation. A band 71 that is on stays on until you change any band in Settings.

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `ofono2mm` 1.9.1+git20261030202047.82d43ea.forky.production |
| Original `/usr/lib/ofono2mm/ofono2mm/types.py` | sha256 `96634b86c270c7b2…` |
| Source | [FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: after a restart the band is listed, then switched on with the call that `enable` uses. Still on after two more starts of the phone (2026-12-25).  
**On a PC:** `enable` with a stand-in for the modem service. `patch.sh` itself has run only on a PC (emulated FuriOS).

## Notes

- Settings does not list band 71, its own list ends at band 66. `enable` uses the same D-Bus call as Settings (`SetCurrentBands`) and keeps all other bands; ofono2mm saves the choice for the next start. Changing any band in Settings switches 71 off again.
- Mobile data can hang after a change of the bands. Switch it off and on once.
- It only helps where your network uses the band. The phone it was tested on stayed on band 66.
- Another version of the file: the script tries the diff and installs it only if every line fits, with a warning.
- An update of `ofono2mm` replaces the file; `status` shows it.
- Works alone or together with ofono2mm-signal-icon, in any order.

**For maintainers:** [FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e), `ofono2mm/types.py`, `_BANDS`: band 71 is missing (byte 19, bit 6 of the modem's mask). The list in gnome-control-center's `cc-wwan-bands-dialog.c` ends at band 66 as well.
