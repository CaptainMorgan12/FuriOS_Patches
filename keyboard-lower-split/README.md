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

| | FuriOS | With this patch |
|---|---|---|
| Letters, numbers and signs in landscape | Full width | Split in two halves |
| Word suggestions in landscape | Row above the letters | In the gap, two columns, 6 in sight |
| Terminal keys in landscape | Row above the letters | In the gap, all 19 in sight |
| Number pad in landscape | Full width | Split: digits at the left; ABC, delete and enter at the right |
| Background visible while the keyboard closes | Yes | No |
| Layout chosen by hand, then a turn | The layout of the app returns | It stays, except in number fields |
| Open keyboard at a turn in GNOME Console | It closes | It stays open, see [Limits](#limits) |
| Icons to switch to the original and back | - | Yes |

- The emoji layout is lower, but not split. Letters keep their size; the keys are lower or closer together.
- Stevia switches word suggestions on and off by itself, depending on the text field: on in Text Editor, off in the terminal and in some search fields. The patch does not change this.
- A long word suggestion takes a whole row. The clipboard button is in the gap too.
- Up to 20 terminal keys fit without scrolling, centred in one column (up to 4 keys), two (8), three (12) or four (20).
- Closing starts 0.1 s later than on FuriOS. Opening is unchanged.

## All layouts

The number above a picture is the height of the keyboard. The pictures were drawn on a PC with the same keyboard program (1.3; 1.5 looks the same).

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

## Undo

```sh
sh patch.sh undo
```

The original files come back, and the keyboard is restarted. `sh patch.sh status` shows whether the patch is active. If no keyboard appears, the commands need an external keyboard or a login over ssh.

## Limits

- **GNOME Console loses its text cursor at a turn.** Tap the terminal once before typing; input before that is lost.
- With "Keep physical size constant" off in Mobile Settings, the keyboard is lower at 200 % and small at lower scales. With it on, the keyboard has the maximum height set here.
- At 150 % scale, about 28 px stay free on both sides in landscape. This is a limit of Stevia.
- "Keyboard original" starts Stevia, also if another on-screen keyboard was set up for Phosh.
- An update of `phosh-osk-stevia` replaces the files, see [FuriOS updates](../README.md#undo-and-furios-updates).

## Tests

| Tested with 1.5 | FLX1s | PC (emulated) |
|---|---|---|
| Icons | 2026-12-31: both switch the keyboard | 27 of 27: tapped as a user without rights in the system, restart, saved original deleted, program damaged, FuriOS update, `undo` |
| Original keyboard with the files of this patch | - | Looks the same in five layouts |
| `patch.sh` | 2026-12-31: `install` with the menu | `install`, update, `undo` |

Tested with older versions and not repeated with 1.5, on the phone on 2026-12-30:

- 1.4, PC: with no language set, the first opening shows English.
- 1.3, phone and PC: an open keyboard stays open at a turn in the terminal. PC only: otherwise it closes as on FuriOS.
- 1.2, phone and PC: terminal keys, word suggestions, and the chosen layout after a turn.
- 1.1, phone and PC: no background while closing (PC: 0 of 20, FuriOS: 5 of 5).
- 1.1, PC: no empty bar and nothing covered in 280 combinations of direction, layout, suggestions and field type.
- 1.1, PC: 74 of 75 of Stevia's own tests. The last one needs data for Malayalam that was missing.

The last two, and the test of every single terminal key, ran with builds before the final version of that number.

**Not tested:** on the phone, the first opening without a language, the cases in which a keyboard does not start, and the number pad and PIN fields one by one.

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
2. [`number-pad.patch`](patches/number-pad.patch) (1.1): `HdyDeck` is as high as its highest page, even a hidden one. The number pad needs 196 points after `pos_keypad_set_letters_visible()` and left an empty bar above every landscape layout. It now counts only while shown.
3. [`height-change.patch`](patches/height-change.patch) (1.1): the new height took effect before the matching picture. The app now gets the room first; height and picture follow together after 100 ms.
4. [`fold.patch`](patches/fold.patch) (1.1): the slide started before the app had drawn in the freed area. It now waits 100 ms.
5. [`keep-layout.patch`](patches/keep-layout.patch) (1.2): Console loses the focus at a turn, the keyboard folds, and every fold ends with a layout selection by field type. Now it is skipped within 1.5 s after a turn. The first width of the surface does not count as a turn (1.4).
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
