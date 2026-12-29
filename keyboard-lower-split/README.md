# keyboard-lower-split

A lower on-screen keyboard. In landscape it is split in two halves, so that the text field and the app above it stay visible.

**Works on:** FuriPhone FLX1s with FuriOS. Not tested on other phones with Phosh.

**The problem:** in landscape, the keyboard of FuriOS (Stevia) covers more than half of the screen. Together with the word suggestions or the keys for the terminal, it hides the text field.

| Height of the keyboard at 200 % scale | FuriOS | With this patch |
|---|---|---|
| Landscape, letters | 400 of 720 px | 328 px (-18 %) |
| Landscape, with word suggestions | 464 px | 328 px (-29 %) |
| Landscape, terminal | 488 px | 328 px (-33 %) |
| Portrait, letters | 496 of 1600 px | 440 px (-11 %) |

![Left: the keyboard of FuriOS covers most of the screen in landscape. Right: with this patch it is lower and split, and the text field is visible](../media/keyboard.png)

*Drawn on a PC with the same keyboard program. The app in the picture is a stand-in.*

**What changes**

- Landscape: every layout is split in two halves, with one half of the space bar on each side. Word suggestions, the clipboard button and the terminal keys move into the gap.
- Portrait: about a tenth lower, not split.
- Letters keep their size. Only the keys are lower or closer together.

## All layouts

Letters, word suggestions, terminal, numbers, emoji and a key held for more signs. The numbers above the pictures are the height of the keyboard.

**Landscape**

![Six layouts in landscape, on the left as in FuriOS, on the right lower and split](../media/keyboard-landscape-all.png)

**Portrait**

![The same six layouts in portrait, as in FuriOS and about a tenth lower with the patch](../media/keyboard-portrait-all.png)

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

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-28: letters, emoji and terminal in portrait and landscape, turning with the keyboard open. That build had the same changes, but no Varnam input (Malayalam).  
**On a PC:** `prebuilt/phosh-osk-stevia` under emulation, portrait and landscape. The tests of Stevia with these changes: 75 of 75 passed. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## For maintainers

[`patches/height-and-split.patch`](patches/height-and-split.patch) applies to Stevia 0.57.0. All new settings are 0 by default and then give the same picture as before; the values above come from `prebuilt/90_keyboard-lower-split.gschema.override`. `src/pos-size-manager.c`: the height is computed from the physical size and has no upper limit; the FLX1s reports 63 x 129 mm. `src/pos-osk-widget.c`: position of the keys in a split row, two boxes for the space bar, nearest key for touches in the gap. `src/pos-input-surface.c`, `src/ui/input-surface.ui`: completion bar and shortcuts in the gap. Not offered to Stevia yet.
