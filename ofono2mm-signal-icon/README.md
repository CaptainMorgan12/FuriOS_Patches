# ofono2mm-signal-icon

The status bar shows mobile signal and "4G" after every restart.

**Works on:** FuriOS. Not tested on other systems with FuriLabs' ofono2mm, the program between the modem and the phone's interface.

**Problem:** after a restart, the icons are sometimes missing, although mobile data works. Only the hardware switch brings them back.

| | Without it | With it |
|---|---|---|
| Modem after a restart | Announced twice within 0.4 seconds | Announced once, when it is ready |
| Icons | Appear by chance | Appear |

The patch changes `main.py`, `mm_modem.py` and `dbus_interface_properties.py` in `/usr/lib/ofono2mm` and adds `object_manager.py`.

## Install

The [menu](../README.md#install) installs it together with [signal-strength-scale](../signal-strength-scale/) as entry "Mobile signal". Without the menu:

```sh
cd ofono2mm-signal-icon
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

Then restart the phone; the script offers it. If mobile data does not connect afterwards, undo the patch and restart.

## Undo

```sh
sh patch.sh undo
```

The originals come back with the same restart. `sh patch.sh status` shows whether the patch is active.

## Limits

- An update of `ofono2mm` replaces the files, and the fault returns. Run `status`, then `install` again.
- Another version of the files is patched only if every line fits, with a warning.
- The patch works alone or with [ofono2mm-band-71](../ofono2mm-band-71/), in any order.

## Tests

| Version | FLX1s | PC |
|---|---|---|
| 1.0 | 2026-12-24, one restart: signal and "4G" at once, mobile data works | About 1300 runs of ofono2mm with a stand-in for oFono, phosh's modem code and, for data, NetworkManager |
| `patch.sh` | `install` | `install`, `undo` (emulated) |

**Not tested:** calls, SMS, a SIM with PIN, airplane mode during the start, 5G.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `ofono2mm` 1.9.1+git20261030202047.82d43ea.forky.production |
| Original `/usr/lib/ofono2mm/ofono2mm/dbus_interface_properties.py` | sha256 `2a6014d7aa080b19…` |
| Original `/usr/lib/ofono2mm/ofono2mm/mm_modem.py` | sha256 `9de637f84a5b20dc…` |
| Original `/usr/lib/ofono2mm/main.py` | sha256 `b883347337d0aa2b…` |
| Source | [FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e) |
| Also used | python3-dbus-fast 4.3.0-1+furios0 (cd9c719), phosh 0.58.0 |

## For maintainers

1. [`0001-announce-each-modem-once.patch`](patches/0001-announce-each-modem-once.patch): ofono2mm gives up its D-Bus name and takes it again twice while it sets up the modem. If two requests of a client overlap, GLib creates a second Modem object. phosh keeps listening to the first, dead one. See `MMInterface.export_new_modem` in `main.py` and `release_request_modemmanager` in `ofono2mm/mm_modem.py`.
2. [`0002-watch-each-interface-once.patch`](patches/0002-watch-each-interface-once.patch): without a network, the program no longer collects unnecessary work every few seconds.
