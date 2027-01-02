# phoc-rotation-fixes

In most Linux apps, the text cursor stays visible above the on-screen keyboard. Apps that are taller than the screen can be pulled into sight. The screen turns without black areas, panels no longer sweep over it, and no bars stay over Android apps.

**Works on:** FuriPhone FLX1s with FuriOS only. Not tested on other phones with Phosh.

**Problem:** phoc is the display server of the phone.

- It shows the turned screen before its content is redrawn, and it moves panels that should stay hidden.
- It makes a window smaller when the keyboard opens. Most toolkits do not scroll to the text cursor then, and in landscape many windows need more height than is left. The keyboard then hides the cursor.

## Turning the screen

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

- One swipe also opens the app switcher over full-screen videos in Linux apps. The top edge works as before.
- The last picture stays for 1 second at most. This happens if a program hangs, or if the phone is turned back and forth quickly. The log then says "didn't adjust to the rotated output in time".
- If a chosen Android app does not draw within 1 second, its old picture appears as before.

## Windows taller than the screen

In landscape, 313 points of height are free at 200 % scale, and 149 with the split keyboard. Some apps need more, for example Usage (360), Software (400) and a mail app (600).

| | Without it | With it |
|---|---|---|
| App that is taller than the screen in landscape | The lower part is cut off and cannot be reached | The finger pulls it into sight, with the keyboard open or closed |

<img src="../media/tall-window.webp" width="460" alt="Mail form taller than the screen, in landscape. Above, FuriOS: lower part cut off, cursor hidden behind the keyboard. Below, with the patch: the finger pulls the last line into sight, the cursor stays visible">

*At real speed. Top: FuriOS. Bottom: with this patch. Both with keyboard-lower-split. The circle marks the finger. Recorded on a PC that emulates the phone, with a mail form drawn for this project.*

- A finger that moves up or down takes the window along until its edge is in sight. The next movement scrolls the content of the app. The app needs no change.
- A pulled window stays in place until the cursor moves or the finger pulls it back.

## Text cursor and keyboard

| Keyboard open | Without it | With it |
|---|---|---|
| GTK4: text, text editor, long forms | The cursor is hidden after opening or turning | Visible |
| GTK4: windows that need more height than is left in landscape, for example the form for a new contact | Hidden, also while typing | Visible |
| GTK3: long forms | Hidden, also while typing | Visible |
| A mail app (GTK3, WebKitGTK) in landscape | Hidden. The last line cannot be reached | Visible, also after a turn |
| Scrolled web pages (WebKitGTK) | Sometimes hidden until a letter is typed | Visible |
| Firefox | Sometimes hidden until a letter is typed | Can still be hidden |
| Terminal, Android apps | - | Unchanged |

![A text in landscape and a form in portrait with the keyboard open. Left: the cursor is hidden behind the keyboard. Right: it is visible above the keyboard](../media/cursor-above-keyboard.png)

*Drawn on a PC that emulates the phone, with test apps.*

When the keyboard opens and after a turn, the app scrolls to its cursor. If the keyboard still hides it after 0.1 seconds, the window moves up as far as needed. It moves back when the keyboard closes.

**Switching it off:** add these lines to `/etc/phosh/phoc.ini` and restart the phone.

```ini
[core]
cursor-above-osk=false
```

To keep the windows of single apps in place, use this line instead. The apps still scroll. The two entries for Firefox are the preset:

```ini
cursor-above-osk-except=firefox*, org.mozilla.firefox*, <app id>
```

Remove these lines before an undo. FuriLabs' phoc does not know them and writes an error to its log.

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

- When the keyboard opens and after a turn, the app gets a short empty input. Web pages and apps can notice it.
- After selecting text, a turn can hide the cursor until something is typed or tapped.
- In Firefox, the cursor can still be hidden, and the window cannot be pulled.
- While a window is moved up, its title bar is out of sight until the keyboard closes or the window is pulled down.
- With the keyboard open, a window can be pulled beyond its text.
- Linux apps in full-screen mode can still show black areas.
- If a finger rests on the home bar during a turn, the panel still slides once.
- An update of `phoc` replaces the program, see [FuriOS updates](../README.md#undo-and-furios-updates).

## Tests

The number in brackets is the version that was tested.

| Test | FLX1s | PC (emulated) |
|---|---|---|
| Text cursor (1.6) | 2027-01-01: after a turn, undo removes only the last word, a selected word stays selected. App switcher, normal use (1.5) | Table below |
| Mail app after a turn (1.6) | 2027-01-01: the cursor is in sight without the finger | Two builds, 15 to 60 lines: in sight in 106 of 106 turns |
| Window taller than the screen (1.5) | 2027-01-01: pulled to its last line | A mail app that needs 600 points: the last line is reached with the keyboard closed. Pulling selects no text (1.6) |
| Turn | 2026-12-30: screen rotation, app switcher, home bar (1.4). 2026-12-24 to 29: quick settings, lock screen, keyboard open (1.0 to 1.3) | No black areas in 36 turns (1.6), late Android app 0 of 24 (build before the final 1.5) |
| Android app chosen after a turn (1.4) | - | Old picture in sight: 0 of 12 (before: 12 of 12, for about 130 ms) |
| `patch.sh` | `install` | `install`, update, `undo` |

| Cursor visible; five states for each app, such as keyboard open, turned, letter typed | Without this change (1.4) | With it (1.6) |
|---|---|---|
| GTK4, six apps | 15 of 30 | 30 of 30 |
| GTK3, form and mail form | 4 of 10 | 10 of 10 |
| Mail form with WebKitGTK (test app), two lengths | 4 of 10 | 10 of 10 |
| Web pages with WebKitGTK, two | 8 of 10 | 10 of 10 |
| Firefox, one text field | 2 of 5 | 5 of 5 |

- The cursor and the animation were recorded with builds of the same source for the PC. The program in this folder started there, moved a window, turned and closed the keyboard.
- The 99 % of the home screen in the first table was measured with a build for the PC and phosh 0.59.

**Not tested:** two displays, scales other than 200 %, the lock screen with a moved window, reading long mails, Asian and right-to-left input. Usage and Software were only measured, not pulled. On the phone, the moment in which an Android app comes to the front was not looked at on its own.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `phoc` 0.58.0-1+furios1+git20261008230537.998aaee.forky.production |
| Original `/usr/bin/phoc` | sha256 `c54ad4c8ec62549f…` |
| Source | [FuriLabs/phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaeeb5db3eb74f040beb1523202780e8eb150). It contains phoc 0.44, although the package says 0.58 |
| wlroots | [FuriLabs/wlroots@9cdb7a0](https://github.com/FuriLabs/wlroots/commit/9cdb7a0) (0.17.4) |

## For maintainers

`prebuilt/phoc` is built from this source plus seven diffs, in this order:

1. [`thumbnail.patch`](patches/thumbnail.patch): in `src/render.c`, `view_render_to_buffer_iterator()`, a second `wlr_matrix_project_box()` overwrites the surface's `buffer_transform`. Only FuriLabs and Droidian have this code.
2. [`panel-flash.patch`](patches/panel-flash.patch): a new folded margin starts a slide although nothing moves (`draggable_layer_surface_handle_commit()` in `src/layer-shell-effects.c`, `arrange_layer()` in `src/layer-shell.c`).
3. [`rotation-hold.patch`](patches/rotation-hold.patch): `src/output.c` draws at once after a turn, while wallpaper, panels and apps still have their old size. Now the last frame stays until they have the new one.
4. [`fullscreen-bars.patch`](patches/fullscreen-bars.patch) (1.3): the first swipe drags the home bar over full-screen apps too, and the bar is hidden when it is folded again.
5. [`android-turn.patch`](patches/android-turn.patch) (1.3): an Android app can draw one more frame for the old direction. The last frame stays until the buffer transform fits, for 250 ms at most.
6. [`android-front.patch`](patches/android-front.patch) (1.4): the buffer transform of an Android window follows every turn, so it does not show whether the content is old. `src/output.c`, `src/render.c` and `src/xdg-surface.c` leave the window out until it has drawn for the new rotation, for 1000 ms at most.
7. [`cursor-above-osk.patch`](patches/cursor-above-osk.patch) (1.5, 1.6): phoc ignored the place of the cursor that apps report with `set_cursor_rectangle` (text-input). The new file `src/osk-shift.c` uses it; 15 other files change. A workaround: the toolkits scroll to the cursor while typing, not at a change of size.

Rules in `src/osk-shift.c`:

- When the keyboard opens and after a turn, `phoc_input_method_relay_reveal_cursor()` sends a zero-width space as preedit and withdraws it at once. Text views and web pages then scroll. An unfinished word is sent again instead.
- Password, number and terminal fields do not get it, nor selected text, which it could replace. GTK3 and WebKitGTK do not report a selection, so a long press counts as one.
- The check waits 100 ms, once. If the reported cursor is covered, the window gets its full height back and slides up in 150 ms.
- A report that cannot be right is ignored, for example more than 40 points below the last tap. For windows taller than the screen, the last tap and the area redrawn by the app give the place.
- A finger that scrolls moves the window first; the app gets a cancel. A long press or a sideways movement does not count.
- Not moved are full-screen windows, windows that are not maximized, windows with scale-to-fit, and the app ids `andromeda*`, `waydroid*` and those in `phoc.ini`.

Related: phoc issue [94](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/94) (keyboard without resizing, open since 2019), and WebKit bug [324091](https://bugs.webkit.org/show_bug.cgi?id=324091) (wrong place of the cursor in scrolled pages). Not offered to phoc yet.

Newer versions of phoc:

- `panel-flash.patch` applies to 0.59.0 and to upstream main (822c0fb, 2026-12-22). It builds there with two names changed: `surface->previous` to `surface->WLR_PRIVATE.previous`, and `output->desktop` to `phoc_server_get_desktop (phoc_server_get_default ())`. With 0.59.0 on a PC, panels sweep over the screen in 0 of 12 turns to portrait (without it: 12 of 12).
- `rotation-hold.patch` does not apply there. Since 0.45 ([merge request 619](https://gitlab.gnome.org/World/Phosh/phoc/-/merge_requests/619)), upstream covers the screen with a black shield until the panels are ready, so black areas remain.
- Related issues: [209](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/209) and [438](https://gitlab.gnome.org/World/Phosh/phoc/-/issues/438).
