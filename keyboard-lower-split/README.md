# keyboard-lower-split

Lowers the on-screen keyboard and splits it in landscape, so that the text field stays visible.

**Works on:** FuriPhone FLX1s with FuriOS. Not tested on other phones with Phosh.

**Problem:** in landscape, the keyboard of FuriOS (Stevia) covers more than half of the screen. With word suggestions or terminal keys it also hides the text field.

| Height at 200 % scale | FuriOS | With this patch |
|---|---|---|
| Landscape, letters or number pad | 400 of 720 px | 328 px (-18 %) |
| Landscape, with word suggestions | 464 px | 328 px (-29 %) |
| Landscape, terminal | 488 px | 328 px (-33 %) |
| Portrait, letters or number pad | 496 of 1600 px | 440 px (-11 %) |

![The keyboard in landscape. Left: FuriOS. Right: lower and split, the text field is visible](../media/keyboard.png)

*Drawn on a PC with the same keyboard program. The app is a stand-in.*

**Versions**

| | FuriOS | 1.0 | 1.1 | 1.2 | 1.3 | 1.4, 1.5 |
|---|---|---|---|---|---|---|
| Letters, numbers and signs in landscape | Full width | Split | Split | Split | Split | Split |
| Word suggestions in landscape | Row above the letters | In the gap, 3 in sight | 3 in sight | Two columns, 6 in sight | 6 in sight | 6 in sight |
| Terminal keys in landscape | Row above the letters | In the gap, 12 of 19 in sight | 12 of 19 | All 19 | All 19 | All 19 |
| Number pad in landscape | Full width | Full width | Split | Split | Split | Split |
| Empty bar above the keys after a PIN field | No | Yes | No | No | No | No |
| Background visible while the keyboard closes | Yes | Yes | No | No | No | No |
| Layout chosen by hand stays at a turn | No | No | No | Yes | Yes | Yes |
| Open keyboard stays open at a turn in GNOME Console | No | No | No | No | Yes | Yes |
| English at the first opening if no language is set | Yes | Yes | Yes | No | No | Yes |
| Icons to switch to the original and back | - | No | No | No | No | 1.5 |

- The emoji layout is lower, but not split.
- Stevia switches word suggestions on and off by itself, depending on the text field: on in Text Editor, off in the terminal and in some search fields. The patch does not change this. The pictures show them in use.
- A long word suggestion takes a whole row. The clipboard button is in the gap too.
- The split number pad has the digits at the left, and ABC, delete and enter at the right.
- Closing starts 0.1 s later than on FuriOS. Opening is unchanged.
- The chosen layout does not stay in number fields. A closed keyboard stays closed at a turn.
- Letters keep their size; the keys are lower or closer together.
- Up to 20 terminal keys fit without scrolling, centred in one column (up to 4 keys), two (8), three (12) or four (20).
- **GNOME Console loses its text cursor at a turn.** Tap the terminal once before typing; input before that is lost.

## All layouts

The number above a picture is the height of the keyboard. The pictures show 1.3, drawn on a PC with the same keyboard program and a keyboard language set. 1.4 and 1.5 look the same.

![Six layouts in landscape. Left: FuriOS. Right: lower and split](../media/keyboard-landscape-all.png)

![Six layouts in portrait. Left: FuriOS. Right: about a tenth lower](../media/keyboard-portrait-all.png)

![Number pad in landscape and portrait. Left: FuriOS. Right: lower, in landscape split](../media/keyboard-number-pad.png)

## Settings

The values are fractions of the screen's width and fit every scale. They take effect at once. `0` switches a limit or the split off.

| Setting | Preset | Meaning |
|---|---|---|
| `max-height-portrait` | 0.618 | Maximum height of the keys in portrait |
| `max-height-landscape` | 0.46 | Maximum height of the keys in landscape |
| `split-landscape` | 0.23 | Width of the gap in landscape |

```sh
gsettings set mobi.phosh.osk split-landscape 0            # lower, but not split
gsettings set mobi.phosh.osk max-height-portrait 0.585    # a little lower in portrait
gsettings reset mobi.phosh.osk split-landscape            # preset of this patch
```

## Install

The [menu](../README.md#install) installs it as entry "Split keyboard". Without the menu:

```sh
cd keyboard-lower-split
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

The script restarts the keyboard. A restart of the phone is not needed. If phoc-rotation-fixes is installed, it has to be 1.2 or newer: with 1.1 the screen can stay in landscape while the keyboard is open.

## Back to the original keyboard without typing

Two icons in the app overview switch the keyboard. They need no password and no network.

| Icon | Keyboard |
|---|---|
| **Keyboard original** | The one of FuriOS, saved by `install` |
| **Keyboard split** | The one of this patch |

- The choice applies to the user who tapped the icon. It stays after a restart of the phone. A notification says which keyboard is on, and the settings stay.
- If the chosen keyboard does not start, the other one starts instead. After a restart of the phone this can take about 30 s.
- After `undo` or an update of FuriOS, the installed keyboard starts, whatever was chosen.

The second way is an external keyboard or a login over ssh, with the commands below.

## Undo

```sh
sh patch.sh undo
```

The original files come back, and the keyboard is restarted. `sh patch.sh status` shows whether the patch is active. If no keyboard appears, the commands need an external keyboard or a login over ssh.

## Limits

- "Keep physical size constant" in Mobile Settings raises the keyboard to the maximum height set here. With it off, the keyboard is lower at 200 % and small at lower scales.
- At 150 % scale, about 28 px stay free on both sides in landscape. This is a limit of Stevia.
- "Keyboard original" starts Stevia, also if another on-screen keyboard was set up for Phosh.
- An update of `phosh-osk-stevia` replaces the files, and the old behaviour returns. Run `status`, then `install` again.
- The script stops at another version of the package. `--force` installs anyway, after a backup. The keyboard may then not start.

## Tests

| Version | FLX1s | PC (emulated) |
|---|---|---|
| 1.5 | 2026-12-31: both icons switch the keyboard | Both icons, tapped as a user without rights in the system: switch, restart, saved original deleted, program damaged, FuriOS update, `undo`. 27 of 27 |
| 1.4 | Not tested | No language set, first opening, landscape and portrait: English (1.3: terminal layout). Suggestions work. Layout and open keyboard stay at a turn in GNOME Console |
| 1.3 | 2026-12-30: an open keyboard stays open in the terminal | GNOME Console 51~rc, one turn there and back: open and closed state stay, also the chosen layout |
| 1.3, closing | - | Closes as before: another app in front, text field left, by hand right after a turn |
| 1.2 | 2026-12-30: terminal keys, suggestions, chosen layout after a turn | Height, keys and suggestions with 3, 8, 19 and 23 terminal keys; portrait unchanged |
| 1.1, background | 2026-12-30: not visible when closing (before: 8 of 13 in a recording) | Closing: 0 of 20 (1.0 and FuriOS: 5 of 5). Suggestions off: 0 of 10 (5 of 5) |
| 1.1, layouts | - | 280 combinations of direction, layout, suggestions and field type: no empty bar, nothing covered |
| 1.0 | 2026-12-28: letters, emoji, terminal, turn | Stevia's own tests: 75 of 75 |
| `patch.sh` | `install` of 1.0, and on 2026-12-31 of 1.5 with the menu. 1.1 to 1.3 were put in place by hand | `install`, update, `undo` |

- The 280 combinations ran with the build before the final 1.1. One fault was found and corrected, and 9 states were repeated. The final program passed 17 steps.
- That build passed 74 of 75 of Stevia's tests. The last one needs data for Malayalam that was missing on the PC.
- Closing was measured with a build of the same source and with apps that draw within 15 and 60 ms.
- The chosen layout and every single terminal key were tested with builds before the final 1.2.
- The icons were tested with systemd 262, both keyboards and a display without a window. The original keyboard looks the same with the files of this patch, in five layouts.

**Not tested:** on the phone, the first opening without a language, the cases of 1.5 in which a keyboard does not start, and the number pad and PIN fields one by one. The 280 combinations and Stevia's tests were not repeated with 1.2 to 1.5.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `phosh-osk-stevia` 0.57.0-2, `phosh-osk-stevia-common` 0.57.0-2 |
| Original `/usr/bin/phosh-osk-stevia` | sha256 `45af376c9cf967cf…` |
| Source | [World/Phosh/stevia, v0.57.0](https://gitlab.gnome.org/World/Phosh/stevia/-/tree/v0.57.0), as packaged by Debian |

## For maintainers

The diffs apply to Stevia 0.57.0 in this order:

1. [`height-and-split.patch`](patches/height-and-split.patch) (1.0) adds the height limits and the split. Its files are listed below.
2. [`number-pad.patch`](patches/number-pad.patch) (1.1): `HdyDeck` is as high as its highest page, even a hidden one. After `pos_keypad_set_letters_visible()` the number pad needs 196 points and left an empty bar of 64 px above every landscape layout. It now counts only while shown.
3. [`height-change.patch`](patches/height-change.patch) (1.1): the new height took effect before the matching picture. The app now gets the room first; height and picture follow together after 100 ms.
4. [`fold.patch`](patches/fold.patch) (1.1): the slide started before the app had drawn in the freed area. It now waits 100 ms.
5. [`keep-layout.patch`](patches/keep-layout.patch) (1.2): Console loses the focus at a turn, the keyboard folds, and every fold ends with a layout selection by field type. The selection is now skipped within 1.5 s after a turn. Since 1.4, the first width of the surface does not count as a turn.
6. [`terminal-keys.patch`](patches/terminal-keys.patch) (1.2) puts the terminal keys in columns of equal width. More than 20 keys scroll.
7. [`suggestions-columns.patch`](patches/suggestions-columns.patch) (1.2) puts the suggestions in two columns and keeps their order.
8. [`stay-open.patch`](patches/stay-open.patch) (1.3): `src/phosh-osk-stevia.c` no longer folds the keyboard if the input method gets inactive within 1.5 s after a turn and the same app is active. It folds later if another app gets active. Folding over D-Bus is not affected.

The icons (1.5) are not a change of Stevia. Their files are in [`files/`](files/):

- `keyboard-lower-split` is called by the icons. "Keyboard original" writes a drop-in for `mobi.phosh.OSK.service` to `~/.config/systemd/user/`; "Keyboard split" removes it. The drop-in starts the saved original, or the installed program if that is missing.
- `keyboard-lower-split.conf` and `.service`: `OnFailure=` starts the other keyboard once if the unit fails. Nothing keeps running.

Files of `height-and-split.patch`:

- `src/pos-size-manager.c`: the height is computed from the physical size, without an upper limit. The FLX1s reports 63 x 129 mm.
- `src/pos-osk-widget.c`: key positions in a split row, two boxes for the space bar, nearest key for touches in the gap.
- `src/pos-input-surface.c`, `src/ui/input-surface.ui`: completion bar and shortcuts in the gap.

The settings are 0 by default, which gives the picture of the original. The presets come from `prebuilt/90_keyboard-lower-split.gschema.override`. FuriOS and Stevia 0.57.0 have the faults of 3 to 5 too. Not offered to Stevia yet.
