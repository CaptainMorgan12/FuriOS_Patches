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

| Behaviour | FuriOS | With this patch | Since |
|---|---|---|---|
| Layouts in landscape, except emoji | Full width | Two halves. Word suggestions, clipboard button and terminal keys are in the gap | 1.0 |
| Number pad in landscape | Full width | Digits left; ABC, delete and enter right | 1.1 |
| The keyboard closes, or suggestions are switched off in portrait | The background is visible for a moment | Not visible. Closing starts 0.1 s later, opening is unchanged | 1.1 |
| Terminal keys in landscape | One row above the letters | All 19 in the gap | 1.2 |
| Word suggestions in landscape | One row above the letters | Two columns, 6 in sight. A long word takes a whole row | 1.2 |
| Turn, after a layout was chosen by hand | The layout of the app returns | The chosen layout stays, except in number fields | 1.2 |
| Turn with the keyboard open | It closes in GNOME Console | It stays open. A closed one stays closed | 1.3 |

- Letters keep their size; the keys are lower or closer together.
- Up to 20 terminal keys fit without scrolling, centred in one column (up to 4 keys), two (8), three (12) or four (20).
- **GNOME Console loses its text cursor at a turn.** Tap the terminal once before typing; input before that is lost.

## All layouts

The number above a picture is the height of the keyboard. The first two pictures show 1.0, the third the gap since 1.2. All are drawn on a PC with the same keyboard program.

![Six layouts in landscape. Left: FuriOS. Right: lower and split](../media/keyboard-landscape-all.png)

![Six layouts in portrait. Left: FuriOS. Right: about a tenth lower](../media/keyboard-portrait-all.png)

![The gap in landscape. Left: 1.1 with 12 terminal keys and 3 suggestions. Right: 1.2 with 19 keys and 6 suggestions](../media/keyboard-gap.png)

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

## Undo

```sh
sh patch.sh undo
```

The original files come back, and the keyboard is restarted. `sh patch.sh status` shows whether the patch is active. If the keyboard does not appear, the commands need a login over ssh or an external keyboard.

## Limits

- "Keep physical size constant" in Mobile Settings raises the keyboard to the maximum height set here. With it off, the keyboard is lower at 200 % and small at lower scales.
- At 150 % scale, about 28 px stay free on both sides in landscape. This is a limit of Stevia.
- An update of `phosh-osk-stevia` replaces the files, and the old behaviour returns. Run `status`, then `install` again.
- The script stops at another version of the package. `--force` installs anyway, after a backup. The keyboard may then not start.

## Tests

| Version | FLX1s | PC (emulated) |
|---|---|---|
| 1.3 | 2026-12-30: an open keyboard stays open in the terminal | GNOME Console 51~rc, one turn there and back: open and closed state stay, also the chosen layout |
| 1.3, closing | - | Closes as before: another app in front, text field left, by hand right after a turn |
| 1.2 | 2026-12-30: terminal keys, suggestions, chosen layout after a turn | Height, keys and suggestions with 3, 8, 19 and 23 terminal keys; portrait unchanged |
| 1.1, background | 2026-12-30: not visible when closing (before: 8 of 13 in a recording) | Closing: 0 of 20 (1.0 and FuriOS: 5 of 5). Suggestions off: 0 of 10 (5 of 5) |
| 1.1, layouts | - | 280 combinations of direction, layout, suggestions and field type: no empty bar, nothing covered |
| 1.0 | 2026-12-28: letters, emoji, terminal, turn | Stevia's own tests: 75 of 75 |
| `patch.sh` | `install` of 1.0; later files put in place by hand | `install`, update, `undo` |

- The 280 combinations ran with the build before the final 1.1. One fault was found and corrected, and 9 states were repeated. The final program passed 17 steps.
- That build passed 74 of 75 of Stevia's tests. The last one needs data for Malayalam that was missing on the PC.
- Closing was measured with a build of the same source and with apps that draw within 15 and 60 ms.
- The chosen layout and every single terminal key were tested with builds before the final 1.2.

**Not tested:** the number pad and PIN fields one by one on the phone. The 280 combinations and Stevia's tests were not repeated with 1.2 and 1.3.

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
5. [`keep-layout.patch`](patches/keep-layout.patch) (1.2): Console loses the focus at a turn, the keyboard folds, and every fold ends with a layout selection by field type. The selection is now skipped within 1.5 s after a turn.
6. [`terminal-keys.patch`](patches/terminal-keys.patch) (1.2) puts the terminal keys in columns of equal width. More than 20 keys scroll.
7. [`suggestions-columns.patch`](patches/suggestions-columns.patch) (1.2) puts the suggestions in two columns and keeps their order.
8. [`stay-open.patch`](patches/stay-open.patch) (1.3): `src/phosh-osk-stevia.c` no longer folds the keyboard if the input method gets inactive within 1.5 s after a turn and the same app is active. It folds later if another app gets active. Folding over D-Bus is not affected.

Files of `height-and-split.patch`:

- `src/pos-size-manager.c`: the height is computed from the physical size, without an upper limit. The FLX1s reports 63 x 129 mm.
- `src/pos-osk-widget.c`: key positions in a split row, two boxes for the space bar, nearest key for touches in the gap.
- `src/pos-input-surface.c`, `src/ui/input-surface.ui`: completion bar and shortcuts in the gap.

The settings are 0 by default, which gives the picture of the original. The presets come from `prebuilt/90_keyboard-lower-split.gschema.override`. FuriOS and Stevia 0.57.0 have the faults of 3 to 5 too. Not offered to Stevia yet.
