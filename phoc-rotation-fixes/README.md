# phoc-rotation-fixes

App switcher pictures the right way round, and no panels and no black areas while the screen turns.

**Applies to:** Prebuilt file: FuriOS on FLX1s only. Not tested on Librem 5 or PinePhone; upstream phoc has the same panel code, so `panel-flash.patch` may help there after a rebuild, with two names changed (see "For maintainers").

**Problem:** (1) in landscape the app switcher shows Android apps turned and squeezed; (2) when the screen turns upright, the top panel and the app switcher sweep over it for a moment; (3) while the screen turns, a part of it is black, on the home screen and at the first turn of a Linux app.

**Cause:** (1) the thumbnail code overwrites the matrix that contains the surface's `buffer_transform`; (2) the panel code starts a slide for folded panels that are at rest; (3) phoc draws at once after a turn, but wallpaper, panels and apps still have their old size, and beside them there is nothing.

**Change:** `/usr/bin/phoc` is replaced by `prebuilt/phoc`, built from the same source plus these three diffs.

**Before:** Android cards are wrong in landscape, panels flash at every turn to upright, and up to 99 % of the home screen is black while it turns upright (55 % with revision 1.0).  
**After:** cards look like the app, folded panels stay hidden, and the last picture stays until everything visible is ready: 0 % black. Shares measured on a PC, the result confirmed on the phone.

![Before: black areas and a panel that sweeps over the screen. After: none of these](../media/rotation.png)

*Top: FuriOS as it comes. Bottom: with this patch, android-rotation and phosh-switcher-cards. Recorded on a PC, 10 times slower.*

- [`patches/thumbnail.patch`](patches/thumbnail.patch): (1) app switcher pictures
- [`patches/panel-flash.patch`](patches/panel-flash.patch): (2) panels at rest
- [`patches/rotation-hold.patch`](patches/rotation-hold.patch): (3) black areas, new in 1.1

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd phoc-rotation-fixes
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
sudo systemd-run --unit=phoc-undo --on-active=5min sh "$PWD/patch.sh" undo --no-prompt
```

If all is well: `sudo systemctl stop phoc-undo.timer`, otherwise the patch is undone after 5 minutes. If the screen is black: wait 5 minutes, then restart the phone with the power button.

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `phoc` 0.58.0-1+furios1+git20261008230537.998aaee.forky.production |
| Original `/usr/bin/phoc` | sha256 `c54ad4c8ec62549f…` |
| Source | [FuriLabs/phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaeeb5db3eb74f040beb1523202780e8eb150) (phoc 0.44 inside, although the package says 0.58) |
| wlroots | [FuriLabs/wlroots@9cdb7a0](https://github.com/FuriLabs/wlroots/commit/9cdb7a0) (0.17.4) |

**On the phone:** FLX1s, FuriOS 14 forky, revision 1.0 on 2026-12-24, 1.1 on 2026-12-25: home screen, Linux apps, Android, app switcher, quick settings, lock screen.  
**On a PC:** `prebuilt/phoc` under emulation, drawing in software; the black shares with the same source built for the PC and phosh 0.59. `patch.sh` itself has run only on a PC (emulated FuriOS).

## Notes

- The last picture stays until wallpaper, panels and the visible app have redrawn, for 1 second at most. That second is reached if a program hangs, or when you turn back and forth quickly (once in the test phone's log, not noticed). The log then says "didn't adjust to the rotated output in time".
- Full-screen Linux apps are not covered by (3).
- A finger resting on the bottom bar while the phone turns still makes the panel slide once.
- `dpkg -V phoc` reports the file as changed. An update of `phoc` replaces it.
- Another version of the package: the script stops. `--force` installs anyway, after a backup; the program may then not start.

**For maintainers:** [FuriLabs/phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaeeb5db3eb74f040beb1523202780e8eb150), `src/render.c` `view_render_to_buffer_iterator()`: a second `wlr_matrix_project_box()` drops the transform (FuriLabs and Droidian only). `src/layer-shell-effects.c` `draggable_layer_surface_handle_commit()` and `src/layer-shell.c` `arrange_layer()`: a new folded margin starts a slide although nothing moves. `panel-flash.patch` applies to 0.59.0 and to upstream main (822c0fb, 2026-12-22), but builds there only with two names changed: `surface->previous` to `surface->WLR_PRIVATE.previous`, and `output->desktop` to `phoc_server_get_desktop (phoc_server_get_default ())`. Tested so with 0.59.0 on a PC: panels sweep over the screen in 12 of 12 turns upright without it, in 0 of 12 with it. `src/output.c`: phoc before 0.45 draws at once after a rotation; since 0.45 ([merge request 619](https://gitlab.gnome.org/World/Phosh/phoc/-/merge_requests/619)) upstream covers the screen with a black shield until the panels are ready. `rotation-hold.patch` keeps the last frame instead; it does not apply to 0.59.0 or upstream main, so black areas remain there. Related: issues [209](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/209) and [438](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/438).
