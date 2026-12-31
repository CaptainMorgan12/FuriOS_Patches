# phoc-rotation-fixes

The screen turns calmly: no black areas, no panels that sweep over it, and no bars left over Android apps.

**Works on:** FuriPhone FLX1s with FuriOS only. Not tested on other phones with Phosh, such as the Librem 5 or the PinePhone.

**The problem:** the display server of the phone (phoc) shows the turned screen before everything on it has been redrawn, and it moves panels that should stay hidden.

| | Without it | With it |
|---|---|---|
| While the screen turns | Part of it is black, on the home screen up to 99 % | The last picture stays until everything is redrawn. Nothing is black |
| Turning back upright | The top panel and the app switcher sweep over the screen | They stay hidden |
| Turning while an Android app is just drawing, with android-rotation | The app stands on one side of the screen for a moment, black beside it | The last picture stays until the app has turned |
| The home bar over an Android app, with android-rotation | The first swipe only shows the bars. They stay over the app and jump away with a flash when the phone turns | The first swipe opens the app switcher. When the bar is let go, everything is gone again |
| Android apps in the app switcher in landscape, with android-rotation | Turned and squeezed | They look like the app |
| An Android app is chosen in the app switcher after the phone was turned, with android-rotation | It lies on its side until it has drawn again | The background is seen for that moment, then the upright app |

The black areas were measured on a PC, and the result was confirmed on the phone.

![Before: black areas and a panel that sweeps over the screen. After: none of these](../media/rotation.png)

*Top: FuriOS as it comes. Bottom: with this patch, android-rotation and phosh-switcher-cards. Recorded on a PC, 10 times slower.*

The patch replaces one program, `/usr/bin/phoc`. The new one, `prebuilt/phoc`, is built from the same source plus these six diffs, in this order:

- [`patches/thumbnail.patch`](patches/thumbnail.patch): Android apps in the app switcher
- [`patches/panel-flash.patch`](patches/panel-flash.patch): panels that sweep over the screen
- [`patches/rotation-hold.patch`](patches/rotation-hold.patch): black areas, corrected in 1.2
- [`patches/fullscreen-bars.patch`](patches/fullscreen-bars.patch): bars over full-screen apps, new in 1.3
- [`patches/android-turn.patch`](patches/android-turn.patch): waits for Android apps, new in 1.3
- [`patches/android-front.patch`](patches/android-front.patch): Android apps that come to the front with a picture from another direction, new in 1.4

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd phoc-rotation-fixes
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

Then restart the phone; the script offers it. Quicker is `sudo systemctl restart phosh.service`: it ends the session and closes all apps, the screen stays black for up to 15 seconds, and the first new session may end at once and start again by itself.

## Undo

```sh
sh patch.sh undo
```

This puts the saved original back. Then restart in the same way.

If the screen stays black, the phone alone has no proven way back: it has no text console, and a restart starts the same file again. The script therefore checks first that the new program starts at all. Safety net, not tried on a phone: before restarting **only the shell**, run

```sh
sudo systemd-run --unit=phoc-undo --on-active=5min sh "$PWD/patch.sh" undo --no-prompt
```

If all is well: `sudo systemctl stop phoc-undo.timer`, otherwise the patch is undone after 5 minutes. If the screen is black: wait 5 minutes, then restart the phone with the power button.

`sh patch.sh status` shows whether the patch is active.

## Environment

| | |
|---|---|
| Package | `phoc` 0.58.0-1+furios1+git20261008230537.998aaee.forky.production |
| Original `/usr/bin/phoc` | sha256 `c54ad4c8ec62549f…` |
| Source | [FuriLabs/phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaeeb5db3eb74f040beb1523202780e8eb150) (phoc 0.44 inside, although the package says 0.58) |
| wlroots | [FuriLabs/wlroots@9cdb7a0](https://github.com/FuriLabs/wlroots/commit/9cdb7a0) (0.17.4) |

**On the phone:** FLX1s, FuriOS 14 forky, revision 1.0 on 2026-12-24, 1.1 on 2026-12-25, 1.2 on 2026-12-28: home screen, Linux apps, Android, app switcher, quick settings, lock screen; with 1.2 also with the on-screen keyboard open. 1.3 on 2026-12-29: no flashes when the phone turns. 1.4 on 2026-12-30: screen rotation, app switcher and home bar work, tried by hand. The moment in which an Android app comes to the front was not looked at on its own; the numbers for it below are from the PC.  
**On a PC:** `prebuilt/phoc` under emulation, drawing in software; the black shares with the same source built for the PC and phosh 0.59. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## Good to know

- **New in 1.4:** Android only draws the app in front. An app that was in the background during a turn therefore comes back with its old picture, lying on its side. Now the background with the bars is seen until the app has drawn. In a test on the PC, the old picture was seen in 12 of 12 cases for about 130 ms before, now in 0 of 12. If the app does not draw within 1 second, the old picture appears as before.
- **New in 1.3:** over a full-screen app, one swipe from the bottom edge is enough, before it took two. This also applies to full-screen videos in Linux apps. While swiping, the top bar stays hidden until the app switcher is open. The top edge works as before: a touch shows the bars, a touch in the app hides them.
- **Revision 1.1 had a fault:** with the on-screen keyboard open, the screen could stay in the old direction until the next touch. 1.2 corrects it. `sh patch.sh install` replaces 1.1, no undo needed.
- The last picture stays for 1 second at most. That happens only if a program hangs, or if the phone is turned back and forth quickly. The log then says "didn't adjust to the rotated output in time".
- Linux apps in full-screen mode can still show black areas.
- If a finger rests on the bottom bar while the phone turns, the panel still slides once.
- An update of `phoc` replaces the program, and the old faults return. Run `status` after an update, then `install` again. `dpkg -V phoc` reports the file as changed.
- Another version of the package: the script stops. `--force` installs anyway, after a backup. The program may then not start.

## For maintainers

[FuriLabs/phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaeeb5db3eb74f040beb1523202780e8eb150), `src/render.c` `view_render_to_buffer_iterator()`: a second `wlr_matrix_project_box()` drops the transform (FuriLabs and Droidian only). `src/layer-shell-effects.c` `draggable_layer_surface_handle_commit()` and `src/layer-shell.c` `arrange_layer()`: a new folded margin starts a slide although nothing moves. `panel-flash.patch` applies to 0.59.0 and to upstream main (822c0fb, 2026-12-22), but builds there only with two names changed: `surface->previous` to `surface->WLR_PRIVATE.previous`, and `output->desktop` to `phoc_server_get_desktop (phoc_server_get_default ())`. Tested so with 0.59.0 on a PC: panels sweep over the screen in 12 of 12 turns upright without it, in 0 of 12 with it. `src/output.c`: phoc before 0.45 draws at once after a rotation; since 0.45 ([merge request 619](https://gitlab.gnome.org/World/Phosh/phoc/-/merge_requests/619)) upstream covers the screen with a black shield until the panels are ready. `rotation-hold.patch` keeps the last frame instead; it does not apply to 0.59.0 or upstream main, so black areas remain there. Related: issues [209](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/209) and [438](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/438). Causes in short: the thumbnail code overwrites the matrix that contains the surface's `buffer_transform`; the panel code starts a slide for folded panels at rest; phoc draws at once after a turn, while wallpaper, panels and apps still have their old size. With revision 1.0, 55 % of the home screen was black. `android-front.patch` (`src/output.c`, `src/render.c`, `src/xdg-surface.c`): the buffer transform of an Android window follows every turn, also in the background, so it does not tell whether the content is old. The patch remembers for which rotation a window last committed a new buffer and leaves the window out of the frame until there is one, for 1000 ms at most.
