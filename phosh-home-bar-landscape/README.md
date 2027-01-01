# phosh-home-bar-landscape

**Optional.** Holding the home bar opens the on-screen keyboard in landscape too, and the app switcher has more room there.

**Works on:** FuriPhone FLX1s with FuriOS only.

**Test first whether it is needed:** turn the phone to landscape and hold the white line at the bottom. If the keyboard opens every time, [phosh-switcher-cards](../phosh-switcher-cards/) is the better choice.

**Problem:** on one FLX1s, the touch screen does not report the full length of a touch that rests within about 12 px of a long edge. In landscape the home bar lies there, so holding it has no effect. Swiping up works. FuriLabs has a report, [issue 319](https://github.com/FuriLabs/issue-tracker/issues/319). Whether other phones are affected is not known.

| Landscape | FuriOS | With this patch |
|---|---|---|
| Height of the home bar | 30 px | 38 px |
| White line, above the edge | 12 to 18 px | 20 to 28 px |
| Part of the bar in which a resting finger is reported | About 18 px | About 26 px |
| Space above the cards in the app switcher | 38 px | 24 px |
| Search bar in the app switcher | 80 px | 64 px |

![Above: the white line of FuriOS lies just above the strip in which a resting finger is lost. Below: with the patch it lies clearly above it](../media/home-bar.png)

*Drawn on a PC, with the measures from the phone.*

Portrait is unchanged. The patch is a workaround: other controls at the long edges stay affected.

It contains [phosh-switcher-cards](../phosh-switcher-cards/) 1.10 and takes its place, because both replace `/usr/libexec/phosh`. Each one installs over the other, no undo needed.

## Install

The [menu](../README.md#install) has it as option "Higher home bar" below "App switcher". `a` never installs it. Without the menu:

```sh
cd phosh-home-bar-landscape
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

Then restart the phone; the script offers it.

## Undo

```sh
sh patch.sh undo
```

FuriLabs' original comes back with the same restart. The app switcher patch goes too. To remove only the higher bar, enter `r 2b` in the menu, or install phosh-switcher-cards over it. `sh patch.sh status` shows whether the patch is active.

If the screen stays black, the phone alone has no proven way back. The section "Undo" of [phosh-switcher-cards](../phosh-switcher-cards/README.md#undo) describes a safety net.

## Limits

- FuriOS switches on the glove mode of the touch screen at every start. The patch was tried with this mode off. With it on, the touch screen reported even fewer touches at the edge.
- Linux apps have 8 px less height in landscape.
- The [limits of phosh-switcher-cards](../phosh-switcher-cards/README.md#limits) apply here too.
- An update of `phosh` replaces the program, see [FuriOS updates](../README.md#undo-and-furios-updates).

## Tests

The app switcher has the same code as [phosh-switcher-cards](../phosh-switcher-cards/README.md#tests). Since its version 1.4, the results on the phone there come from this program. Only the higher bar is listed here, with the version that was tested.

| Test | FLX1s | PC (emulated) |
|---|---|---|
| Home bar held in landscape | 2026-12-28: works better (1.0). 2026-12-30: app switcher, home bar and screen rotation (1.4) | Over Linux and Android apps in both directions, search field with the keyboard, lock screen in portrait (1.3) |
| App switcher in landscape (1.3) | 2026-12-29: two rows of apps | - |
| `patch.sh` | `install` | `install`, update, `undo` |

**Not tested:** the higher bar with the glove mode on. The untested points of phosh-switcher-cards about cards and prompts apply here too.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production |
| Original `/usr/libexec/phosh` | sha256 `a6122daa18319e46…` |
| Source | [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) |

## For maintainers

`prebuilt/phosh` is built from this source plus 16 diffs. The first 15 are those of [phosh-switcher-cards](../phosh-switcher-cards/README.md#for-maintainers), in the same order. The last one is [`home-bar-landscape.patch`](patches/home-bar-landscape.patch):

- `src/home.c`: the height of the bar follows the shape of the surface in `on_configure_event()`. Margin, exclusive zone and progress use it instead of `PHOSH_HOME_BAR_HEIGHT`. The offset is a constant in `src/home.h`.
- `src/shell.c`: usable area in landscape.
- `src/background.c`: height of the bar without wallpaper in landscape.
- `src/stylesheet/common*.css`: position and size of the line.

The patch is made for one display and not meant for upstream.
