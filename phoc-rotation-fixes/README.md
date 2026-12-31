# phoc-rotation-fixes

The screen turns without black areas. Panels no longer sweep over it, and no bars stay over Android apps.

**Works on:** FuriPhone FLX1s with FuriOS only. Not tested on other phones with Phosh, such as the Librem 5 or the PinePhone.

**Problem:** phoc, the display server of the phone, shows the turned screen before its content is redrawn. It also moves panels that should stay hidden.

| | Without it | With it |
|---|---|---|
| Turn | Parts of the screen are black, up to 99 % of the home screen | The last picture stays until everything is redrawn |
| Turn back to portrait | The top panel and the app switcher sweep over the screen | They stay hidden |
| Turn while an Android app draws * | The app stands at one side for a moment, with black beside it | The last picture stays until the app has turned |
| Swipe up over an Android app * | The first swipe only shows the bars. They stay, and jump away at the next turn | The first swipe opens the app switcher. The bars are hidden afterwards |
| Card of an Android app in landscape * | Turned and squeezed | Looks like the app |
| Android app chosen in the app switcher after a turn * | Lies on its side until it has drawn | The background is visible for that moment |

\* With [android-rotation](../android-rotation/) installed.

![Before: black areas and a panel that sweeps over the screen. After: none of these](../media/rotation.png)

*Top: FuriOS. Bottom: with this patch, android-rotation and phosh-switcher-cards. Recorded on a PC, 10 times slower.*

- One swipe also opens the app switcher over full-screen videos in Linux apps. The top edge works as before: a touch shows the bars, and a touch in the app hides them.
- The last picture stays for 1 second at most. This happens if a program hangs, or if the phone is turned back and forth quickly. The log then says "didn't adjust to the rotated output in time".
- If a chosen Android app does not draw within 1 second, its old picture appears as before.

The patch replaces one program, `/usr/bin/phoc`.

## Install

The [menu](../README.md#install) installs it as entry "Screen rotation". Without the menu:

```sh
cd phoc-rotation-fixes
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

Then restart the phone; the script offers it. `sudo systemctl restart phosh.service` is quicker. It closes all apps, and the screen stays black for up to 15 seconds. The first new session may end at once and start again by itself.

## Undo

```sh
sh patch.sh undo
```

The original comes back with the same restart. `sh patch.sh status` shows whether the patch is active.

**If the screen stays black,** the phone alone has no proven way back. It has no text console, and a restart starts the same file again. The script therefore checks before the installation that the new program starts. This safety net was not tried on a phone. Before restarting **only the shell**, run:

```sh
sudo systemd-run --unit=phoc-undo --on-active=5min sh "$PWD/patch.sh" undo --no-prompt
```

If all is well, stop it with `sudo systemctl stop phoc-undo.timer`. Otherwise the patch is undone after 5 minutes. With a black screen, wait 5 minutes, then restart the phone with the power button.

## Limits

- Linux apps in full-screen mode can still show black areas.
- If a finger rests on the home bar during a turn, the panel still slides once.
- An update of `phoc` replaces the program, and the old faults return. Run `status`, then `install` again. `dpkg -V phoc` reports the file as changed.
- The script stops at another version of the package. `--force` installs anyway, after a backup. The program may then not start.

## Tests

| Version | FLX1s | PC (emulated) |
|---|---|---|
| 1.4 | 2026-12-30: screen rotation, app switcher and home bar | A chosen Android app with its old picture: 0 of 12 (before: 12 of 12, for about 130 ms) |
| 1.3 | 2026-12-29: no flashes at a turn | - |
| 1.0 to 1.2 | 2026-12-24 to 28: home screen, Linux and Android apps, app switcher, quick settings, lock screen, turn with the keyboard open | Black areas, measured with a build for the PC and phosh 0.59 |
| `patch.sh` | `install` | `install`, update, `undo` |

On the PC, phoc draws in software.

**Not tested:** on the phone, the moment in which an Android app comes to the front was not looked at on its own.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `phoc` 0.58.0-1+furios1+git20261008230537.998aaee.forky.production |
| Original `/usr/bin/phoc` | sha256 `c54ad4c8ec62549f…` |
| Source | [FuriLabs/phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaeeb5db3eb74f040beb1523202780e8eb150). It contains phoc 0.44, although the package says 0.58 |
| wlroots | [FuriLabs/wlroots@9cdb7a0](https://github.com/FuriLabs/wlroots/commit/9cdb7a0) (0.17.4) |

## For maintainers

`prebuilt/phoc` is built from this source plus six diffs, in this order:

1. [`thumbnail.patch`](patches/thumbnail.patch): in `src/render.c`, `view_render_to_buffer_iterator()`, a second `wlr_matrix_project_box()` overwrites the matrix with the surface's `buffer_transform`. Only the versions of FuriLabs and Droidian have this code.
2. [`panel-flash.patch`](patches/panel-flash.patch): a new folded margin starts a slide although nothing moves. See `draggable_layer_surface_handle_commit()` in `src/layer-shell-effects.c` and `arrange_layer()` in `src/layer-shell.c`.
3. [`rotation-hold.patch`](patches/rotation-hold.patch): `src/output.c` draws at once after a turn, while wallpaper, panels and apps still have their old size. The patch keeps the last frame until they have the new one.
4. [`fullscreen-bars.patch`](patches/fullscreen-bars.patch) (1.3): the first swipe drags the home bar over full-screen apps too, and the bar is hidden when it is folded again.
5. [`android-turn.patch`](patches/android-turn.patch) (1.3): an Android app can draw one more frame for the old direction. The patch keeps the last frame until the buffer transform fits, for 250 ms at most.
6. [`android-front.patch`](patches/android-front.patch) (1.4): the buffer transform of an Android window follows every turn, so it does not show whether the content is old. The patch remembers for which rotation a window last drew. It leaves the window out until there is a new buffer, for 1000 ms at most. See `src/output.c`, `src/render.c` and `src/xdg-surface.c`.

Newer versions of phoc:

- `panel-flash.patch` applies to 0.59.0 and to upstream main (822c0fb, 2026-12-22). It builds there with two names changed: `surface->previous` to `surface->WLR_PRIVATE.previous`, and `output->desktop` to `phoc_server_get_desktop (phoc_server_get_default ())`.
- With 0.59.0 on a PC, panels sweep over the screen in 12 of 12 turns to portrait without this patch, and in 0 of 12 with it.
- `rotation-hold.patch` does not apply there. Since 0.45 ([merge request 619](https://gitlab.gnome.org/World/Phosh/phoc/-/merge_requests/619)), upstream covers the screen with a black shield until the panels are ready, so black areas remain.
- Related issues: [209](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/209) and [438](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/438).
