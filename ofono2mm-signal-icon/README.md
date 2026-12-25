# ofono2mm-signal-icon

Mobile signal and "4G" appear after every start of the phone.

**Applies to:** FuriOS with FuriLabs' ofono2mm. Not tested outside FuriOS; may apply to other systems that use FuriLabs' ofono2mm.

**Problem:** after a start the status bar sometimes shows no mobile signal and no "4G", although mobile data works. Only the hardware switch brings the icon back.

**Cause:** ofono2mm gives up and retakes its D-Bus name twice while it sets up the modem. If the two requests of a client overlap, GLib creates a second Modem object and phosh keeps listening to the first, dead one.

**Change:** `main.py`, `mm_modem.py` and `dbus_interface_properties.py` in `/usr/lib/ofono2mm`, plus the new `object_manager.py`. The modem is announced once, when it is complete.

**Before:** the modem is announced twice within 0.4 s; the icon depends on timing.  
**After:** it is announced once, and later changes arrive.

- [`patches/0001-announce-each-modem-once.patch`](patches/0001-announce-each-modem-once.patch): the fix
- [`patches/0002-watch-each-interface-once.patch`](patches/0002-watch-each-interface-once.patch): no additional handler every few seconds while there is no network

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd ofono2mm-signal-icon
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
| Package | `ofono2mm` 1.9.1+git20261030202047.82d43ea.forky.production |
| Original `/usr/lib/ofono2mm/ofono2mm/dbus_interface_properties.py` | sha256 `2a6014d7aa080b19…` |
| Original `/usr/lib/ofono2mm/ofono2mm/mm_modem.py` | sha256 `9de637f84a5b20dc…` |
| Original `/usr/lib/ofono2mm/main.py` | sha256 `b883347337d0aa2b…` |
| Source | [FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e) |
| Also used | python3-dbus-fast 4.3.0-1+furios0 (cd9c719), phosh 0.58.0 |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: one restart, signal and "4G" at once, mobile data works.  
**On a PC:** about 1300 runs of ofono2mm with a stand-in for oFono, phosh's own modem code and, for data, the real NetworkManager. `patch.sh` itself has run only on a PC (emulated FuriOS).

## Notes

- One restart of the phone so far, icon and mobile data were right at once. Not tested: calls, SMS, SIM PIN, airplane mode at the start, 5G.
- If mobile data does not connect after the restart: undo and restart.
- Another version of the file: the script tries the diff and installs it only if every line fits, with a warning.
- An update of `ofono2mm` replaces the files; `status` shows it.
- Works alone or together with ofono2mm-band-71, in any order.

**For maintainers:** [FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e), `main.py` (`MMInterface.export_new_modem`), `ofono2mm/mm_modem.py` (`release_request_modemmanager`): releasing the bus name makes clients enumerate again while the first enumeration is still running.
