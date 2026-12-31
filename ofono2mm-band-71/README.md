# ofono2mm-band-71

**Optional.** LTE band 71 (600 MHz), which is used in North America, can be switched on.

**Works on:** FuriOS on phones whose modem supports band 71, such as the FLX1s. Not tested on other systems with FuriLabs' ofono2mm.

**Problem:** the modem supports band 71, but the list of FuriOS does not contain it.

| | Without it | With it |
|---|---|---|
| Band 71 | Always off. Every change of the bands in Settings switches it off | Listed, `sh patch.sh enable` switches it on |

The patch adds one line to `/usr/lib/ofono2mm/ofono2mm/types.py`:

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

The [menu](../README.md#install) has it as option "Band 71" below "Mobile signal". `a` never installs it. Without the menu:

```sh
cd ofono2mm-band-71
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

Then restart the phone (the script offers it), and switch the band on:

```sh
sh patch.sh enable
```

`enable` keeps all other bands. The choice survives a restart.

## Undo

```sh
sh patch.sh undo
```

The original comes back with the same restart. If band 71 is on, it stays on until any band is changed in Settings. `sh patch.sh status` shows whether the patch is active.

## Limits

- The patch only helps where the network uses this band. The test phone stayed on band 66.
- Settings does not show band 71 and switches it off if any band is changed there. Run `enable` again then.
- Mobile data can hang after a change of the bands. Switch it off and on once.
- An update of `ofono2mm` replaces the file. Run `status`, then `install` again.
- Another version of the file is patched only if every line fits, with a warning.
- The patch works alone or with [ofono2mm-signal-icon](../ofono2mm-signal-icon/), in any order.

## Tests

| Version | FLX1s | PC |
|---|---|---|
| 1.0 | 2026-12-24: the band is listed and can be switched on. 2026-12-25: still on after two more starts | `enable` with a stand-in for the modem service |
| `patch.sh` | `install` | `install`, `undo` (emulated) |

**Not tested:** a connection over band 71. On the phone, the band was switched on with the call that `enable` uses.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `ofono2mm` 1.9.1+git20261030202047.82d43ea.forky.production |
| Original `/usr/lib/ofono2mm/ofono2mm/types.py` | sha256 `96634b86c270c7b2…` |
| Source | [FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e) |

## For maintainers

Band 71 is missing in `_BANDS`, `ofono2mm/types.py` (byte 19, bit 6 of the modem's mask). The list in `cc-wwan-bands-dialog.c` of gnome-control-center ends at band 66 too. `enable` uses the same D-Bus call as Settings, `SetCurrentBands`.
