# ofono2mm-signal-icon

Mobile signal and "4G" always appear in the status bar after a restart.

**Works on:** FuriOS. Not tested on other systems that use FuriLabs' ofono2mm, the program between the modem and the phone's interface.

**The problem:** after a restart, the status bar sometimes shows no mobile signal and no "4G", although mobile data works. Only the hardware switch brings the icons back. The cause: the modem is announced twice within 0.4 seconds, and sometimes the phone's interface listens to the wrong one of the two.

| | Without it | With it |
|---|---|---|
| After a restart | The modem is announced twice, and it depends on chance whether the icons appear | It is announced once, when it is ready. The icons appear |

**What the patch does:** it changes `main.py`, `mm_modem.py` and `dbus_interface_properties.py` in `/usr/lib/ofono2mm` and adds `object_manager.py`.

- [`patches/0001-announce-each-modem-once.patch`](patches/0001-announce-each-modem-once.patch): the fix
- [`patches/0002-watch-each-interface-once.patch`](patches/0002-watch-each-interface-once.patch): without a network, the program no longer collects unnecessary work every few seconds

Lines with `-` are the original, lines with `+` are the patched version.

## Install

With the [menu](../README.md#install), entry "Mobile signal" (together with [signal-strength-scale](../signal-strength-scale/)), or only this one:

```sh
cd ofono2mm-signal-icon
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
| Package | `ofono2mm` 1.9.1+git20261030202047.82d43ea.forky.production |
| Original `/usr/lib/ofono2mm/ofono2mm/dbus_interface_properties.py` | sha256 `2a6014d7aa080b19…` |
| Original `/usr/lib/ofono2mm/ofono2mm/mm_modem.py` | sha256 `9de637f84a5b20dc…` |
| Original `/usr/lib/ofono2mm/main.py` | sha256 `b883347337d0aa2b…` |
| Source | [FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e) |
| Also used | python3-dbus-fast 4.3.0-1+furios0 (cd9c719), phosh 0.58.0 |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: one restart, signal and "4G" at once, mobile data works.  
**On a PC:** about 1300 runs of ofono2mm with a stand-in for oFono, phosh's own modem code and, for data, the real NetworkManager. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## Good to know

- Tested with one restart of the phone: icons and mobile data were right at once. Not tested: calls, SMS, a SIM with PIN, airplane mode during the start, 5G.
- If mobile data does not connect after the restart, undo the patch and restart.
- An update of `ofono2mm` replaces the files, and the old fault returns. Run `status` after an update, then `install` again.
- If the version of the files on the phone is a different one, the script tries the change anyway and installs it only if every line fits. A warning is shown then.
- Works alone or together with [ofono2mm-band-71](../ofono2mm-band-71/), in any order.

## For maintainers

[FuriLabs/ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea178977ee2bf90baa202720413d39a691e), `main.py` (`MMInterface.export_new_modem`), `ofono2mm/mm_modem.py` (`release_request_modemmanager`): releasing the bus name makes clients enumerate again while the first enumeration is still running. ofono2mm gives up and retakes its D-Bus name twice while it sets up the modem; if the two requests of a client overlap, GLib creates a second Modem object and phosh keeps listening to the first, dead one.
