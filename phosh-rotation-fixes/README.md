# phosh-rotation-fixes

Three faults around turning the screen.

**Applies to:** Prebuilt file: FuriOS on FLX1s only. Not tested on other Phosh phones; upstream phosh has the same code in all three places, so the source patches may help there after a rebuild.

**Problem:** (1) the rotation lock in landscape is sometimes lost after locking and unlocking; (2) after quick turning the screen sometimes stays the wrong way; (3) a card in the app switcher stays half turned if you turn the phone while it is open.

**Cause:** (1) an old value survives an unlock with automatic rotation; (2) a new direction is dropped while a turn is still on its way; (3) the picture is taken before the app has redrawn, and later pictures are ignored.

**Change:** `/usr/libexec/phosh` is replaced by `prebuilt/phosh`, built from the same source plus these three diffs.

**Before:** the screen or a card can end up in the wrong direction and stay there.  
**After:** the direction is right after unlocking and after quick turns, and the card corrects itself.

- [`patches/rotation-lock.patch`](patches/rotation-lock.patch): (1) rotation lock
- [`patches/rotation-sensor.patch`](patches/rotation-sensor.patch): (2) quick turns
- [`patches/overview-refresh.patch`](patches/overview-refresh.patch): (3) card in the app switcher

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd phosh-rotation-fixes
sh patch.sh check      # looks whether it fits, changes nothing
sh patch.sh install
```

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

Then restart the phone; the script offers it. Quicker is `sudo systemctl restart phosh.service`: it logs you out and closes all apps, the screen stays black for up to 15 seconds, and the first new session may end at once and start again by itself.

## Undo

```sh
sh patch.sh undo
```

Puts the saved original back, then the same restart.

If the screen stays black, the phone alone has no proven way back: it has no text console, and a restart starts the same file again. The script therefore checks first that the new program starts at all. Safety net, not tried on a phone: before restarting **only the shell**, run

```sh
sudo systemd-run --unit=phosh-undo --on-active=5min sh "$PWD/patch.sh" undo --no-prompt
```

If all is well: `sudo systemctl stop phosh-undo.timer`, otherwise the patch is undone after 5 minutes. If the screen is black: wait 5 minutes, then restart the phone with the power button.

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production |
| Original `/usr/libexec/phosh` | sha256 `a6122daa18319e46…` |
| Source | [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: rotation lock, quick turns, card of an Android app.  
**On a PC:** `prebuilt/phosh` under emulation, with stand-ins for sensor and lock. `patch.sh` itself has run only on a PC (emulated FuriOS).

## Notes

- phosh is also the lock screen: unlock once right after the restart to see that all is well.
- The card corrects itself only if the app sends its title again after the turn. The composer in android-rotation does that.
- With automatic rotation on, turns made by other programs such as `wlr-randr` are undone at once. Switch the rotation lock on for that.
- `dpkg -V phosh` reports the file as changed. An update of `phosh` replaces it.
- Another version of the package: the script stops. `--force` installs anyway, after a backup; the program may then not start.

**For maintainers:** [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c), `src/rotation-manager.c` `on_lockscreen_manager_locked()`: `prelock_transform` is not reset; `on_monitor_configured()`: the sensor is not looked at again; `src/overview.c` `on_toplevel_changed()`: ignored while the overview is open. The three diffs also apply to 0.59.0 and to upstream main (8aea911, 2026-12-24) as they are. Tested with 0.59.0 on a PC, unpatched against patched: rotation lock lost after unlocking 4 of 19 checks against 0, stuck after quick turns 5 of 80 against 0, sideways card stays against corrects itself with the next title. Not tested on a phone.
