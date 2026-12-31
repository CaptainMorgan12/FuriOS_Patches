# keyboard-lower-split

A lower on-screen keyboard. In landscape it is split in two halves, so that the text field and the app above it stay visible.

**Works on:** FuriPhone FLX1s with FuriOS. Not tested on other phones with Phosh.

**The problem:** in landscape, the keyboard of FuriOS (Stevia) covers more than half of the screen. Together with the word suggestions or the keys for the terminal, it hides the text field.

| Height of the keyboard at 200 % scale | FuriOS | With this patch |
|---|---|---|
| Landscape, letters | 400 of 720 px | 328 px (-18 %) |
| Landscape, with word suggestions | 464 px | 328 px (-29 %) |
| Landscape, terminal | 488 px | 328 px (-33 %) |
| Landscape, number pad | 400 px | 328 px (-18 %) |
| Portrait, letters or number pad | 496 of 1600 px | 440 px (-11 %) |

![Left: the keyboard of FuriOS covers most of the screen in landscape. Right: with this patch it is lower and split, and the text field is visible](../media/keyboard.png)

*Drawn on a PC with the same keyboard program. The app in the picture is a stand-in.*

**What changes**

- Landscape: every layout except emoji is split in two halves, with one half of the space bar on each side. Word suggestions, the clipboard button and the terminal keys move into the gap.
- The number pad is as high as the letters. In landscape the digits are on the left, ABC, delete and enter on the right. There, the height stays the same between text and number fields.
- Portrait: about a tenth lower, not split.
- Letters keep their size. Only the keys are lower or closer together.
- When the keyboard closes, the app gets its room first, and the keyboard starts to move 0.1 seconds later. Opening is as fast as before.

**New in 1.1**

| | 1.0 | 1.1 |
|---|---|---|
| Landscape, after a field for a PIN or phone number | An empty bar of 64 px stays above every layout until the keyboard is restarted | No empty bar |
| Number pad in landscape | Not split; with letters on its keys 392 px high | Split, 328 px |
| Word suggestions are switched off in portrait | The background is visible for a moment where the suggestions were, in 5 of 5 tries on the PC | Not visible, 0 of 10 |
| The keyboard closes | The background is visible above it for a moment, in 5 of 5 tries on the PC | Not visible, 0 of 20 |

The last row was measured with apps that need 15 and 60 ms to draw, and with a build of the same source, not with the packaged file. The keyboard of FuriOS shows the background in both cases too, in 5 of 5 tries each.

## All layouts

Letters, word suggestions, terminal, numbers, emoji and a key held for more signs. The numbers above the pictures are the height of the keyboard.

**Landscape**

![Six layouts in landscape, on the left as in FuriOS, on the right lower and split](../media/keyboard-landscape-all.png)

**Portrait**

![The same six layouts in portrait, as in FuriOS and about a tenth lower with the patch](../media/keyboard-portrait-all.png)

**Number pad, new in 1.1**

![The number pad for phone numbers in landscape and portrait, on the left as in FuriOS, on the right with the patch: in landscape the digits are on the left and ABC, delete and enter on the right](../media/keyboard-number-pad.png)

*Drawn on a PC with the same keyboard program. The app above it is left out.*

## Install

```sh
cd keyboard-lower-split
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it. The script restarts the keyboard; a restart of the phone is not needed.

**With phoc-rotation-fixes:** revision 1.2 or newer is needed. With 1.1 the screen can stay in landscape while the keyboard is open.

## Settings

The values are fractions of the screen's width, so they fit every scale. They take effect at once.

| Setting | Value of this patch | Meaning |
|---|---|---|
| `max-height-portrait` | 0.618 | Maximum height of the keys in portrait |
| `max-height-landscape` | 0.46 | Maximum height of the keys in landscape |
| `split-landscape` | 0.23 | Width of the gap in landscape |

`0` switches a limit or the split off. Examples:

```sh
gsettings set mobi.phosh.osk split-landscape 0            # lower, but not split
gsettings set mobi.phosh.osk max-height-portrait 0.585    # a little lower in portrait
gsettings reset mobi.phosh.osk split-landscape            # back to the value of this patch
```

## Undo

```sh
sh patch.sh undo
```

Puts the original files back and restarts the keyboard. `sh patch.sh status` shows whether the patch is active.

The commands need a working keyboard. If it does not appear, the way back is a login from another device with ssh, or an external keyboard.

## Limits

- The switch "Keep physical size constant" in Mobile Settings raises the keyboard up to the maximum height set here. With it off, the keyboard is lower at 200 % and small at lower scales.
- At 150 % scale, about 28 px stay free on both sides in landscape. This is a limit of Stevia.
- An update of `phosh-osk-stevia` replaces the files. After an update: `status`, then `install` again.
- Another version of the package: the script stops. `--force` installs anyway, after a backup; the keyboard may then not start.

## Environment

| | |
|---|---|
| Package | `phosh-osk-stevia` 0.57.0-2, `phosh-osk-stevia-common` 0.57.0-2 |
| Original `/usr/bin/phosh-osk-stevia` | sha256 `45af376c9cf967cf…` |
| Source | [World/Phosh/stevia, v0.57.0](https://gitlab.gnome.org/World/Phosh/stevia/-/tree/v0.57.0), as packaged by Debian |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-28, 1.0: letters, emoji and terminal in portrait and landscape, turning with the keyboard open. That build had the same changes, but no Varnam input (Malayalam). 1.1 on 2026-12-30, the same program, put in place by hand: opening and closing look right, no background is visible any more. In a recording of the same phone with the build before, it was visible in 8 of 13 closings. The number pad and the bar after a PIN field were not reported on one by one.  
**On a PC:** `prebuilt/phosh-osk-stevia` under emulation, portrait and landscape. For 1.1: 280 combinations of direction, layout, suggestions and kind of text field, checked for empty bars, height and covered elements, in two runs with the build before the last one. One fault was found and corrected; that state and its neighbours, 9 in all, were right afterwards. The whole run was not repeated with the final program; 17 steps with it were right. The tests of Stevia: 75 of 75 passed with 1.0. With the build before the last one of 1.1, 74 of 75; the remaining one needs data for Malayalam that was missing on the PC. `patch.sh` 1.0 has run on the phone as `install`; 1.1, the update and `undo` only on a PC (emulated FuriOS).

## For maintainers

The four diffs apply to Stevia 0.57.0 in this order: [`height-and-split.patch`](patches/height-and-split.patch), [`number-pad.patch`](patches/number-pad.patch), [`height-change.patch`](patches/height-change.patch), [`fold.patch`](patches/fold.patch); the last three are new in 1.1. All new settings are 0 by default and then give the same picture as before; the values above come from `prebuilt/90_keyboard-lower-split.gschema.override`. `src/pos-size-manager.c`: the height is computed from the physical size and has no upper limit; the FLX1s reports 63 x 129 mm. `src/pos-osk-widget.c`: position of the keys in a split row, two boxes for the space bar, nearest key for touches in the gap. `src/pos-input-surface.c`, `src/ui/input-surface.ui`: completion bar and shortcuts in the gap. Cause of the empty bar: `HdyDeck` is as high as its highest page, also when that page is hidden, and the number pad needs 196 points once `pos_keypad_set_letters_visible()` was called; now it counts only while it is shown. The background was visible because the new height and the exclusive zone took effect before the picture of the keyboard and of the app belonged to it; FuriOS and Stevia 0.57.0 have the same order. Now the app gets the room first, and the height changes with the matching picture 100 ms later. Not offered to Stevia yet.
