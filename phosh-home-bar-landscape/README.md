# phosh-home-bar-landscape

**Optional.** Holding the home bar opens the on-screen keyboard in landscape too, and the app switcher has more room there. Only for phones on which this does not work.

**Works on:** FuriPhone FLX1s with FuriOS only.

**Test first whether it is needed:** turn the phone to landscape and hold the white line at the bottom. If the keyboard opens every time, this patch is not needed, and [phosh-switcher-cards](../phosh-switcher-cards/) is the better choice.

**The problem:** on one FLX1s, the touch screen does not report a finger in full length that rests within about 12 px of a long edge of the display. In landscape the home bar lies there, so holding it does nothing. Swiping up works. Reported to FuriLabs as [issue 319](https://github.com/FuriLabs/issue-tracker/issues/319). Whether other phones are affected is not known.

**What the patch does:** in landscape, the bar is a little higher and its line sits further away from the edge. Portrait is unchanged. In the open app switcher the bar is at the top, where nobody holds it: there it takes less room than before (new in 1.3). It is a workaround: other controls at the long edges are not helped by it. Over Android apps, holding the bar does not open the keyboard, because Android has its own (new in 1.3).

| Landscape | FuriOS | With this patch |
|---|---|---|
| Height of the bar | 30 px | 38 px |
| Space above the cards in the app switcher | 38 px | 24 px |
| Search bar in the app switcher | 80 px | 64 px |
| White line, above the edge | 12 to 18 px | 20 to 28 px |
| Part of the bar in which a resting finger is reported | about 18 px | about 26 px |

![Above: the white line of FuriOS lies just above the strip in which a resting finger is lost. Below: with the patch it lies clearly above it](../media/home-bar.png)

*Drawn on a PC, with the measures from the phone.*

**Contains [phosh-switcher-cards](../phosh-switcher-cards/)** and takes its place: only one of the two can be installed. Each one installs over the other, no undo needed.

The patch replaces one program, `/usr/libexec/phosh`. The new one, `prebuilt/phosh`, is built from the same source plus these ten diffs, in this order:

- [`overview-refresh.patch`](patches/overview-refresh.patch), [`rotation-lock.patch`](patches/rotation-lock.patch), [`rotation-sensor.patch`](patches/rotation-sensor.patch), [`switcher-cards.patch`](patches/switcher-cards.patch), [`spinner-locked.patch`](patches/spinner-locked.patch), [`card-width.patch`](patches/card-width.patch), [`android-fullscreen-button.patch`](patches/android-fullscreen-button.patch), [`later-pictures.patch`](patches/later-pictures.patch), [`android-no-osk.patch`](patches/android-no-osk.patch): the same as in phosh-switcher-cards 1.5
- [`home-bar-landscape.patch`](patches/home-bar-landscape.patch): the higher bar, always the last one

**New in 1.4:** the two changes of [phosh-switcher-cards 1.5](../phosh-switcher-cards/README.md#environment): cards of windows that need up to three times the usable height fill their width too, and a card that was swiped to but not tapped no longer lies on its side after a turn. The home bar is unchanged.

## Install

With the [menu](../README.md#install), option "Higher home bar" below "App switcher". It is never installed by `a`. Or:

```sh
cd phosh-home-bar-landscape
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it. Then restart the phone; the script offers it.

**Glove mode:** the patch was tried with the glove mode of the touch screen switched off. FuriOS switches it on at every start. With it on, the touch screen reported even fewer touches at the edge; whether the higher bar is enough then was not tried.

## Undo

```sh
sh patch.sh undo
```

Puts FuriLabs' original back, then the same restart. The app switcher patch goes too. To remove only the higher bar, enter `r 2b` in the menu, or install phosh-switcher-cards over it. `sh patch.sh status` shows whether the patch is active.

If the screen stays black, the phone alone has no proven way back: a restart starts the same file again. The section "Undo" of [phosh-switcher-cards](../phosh-switcher-cards/README.md#undo) describes a safety net.

## Limits

- Linux apps have 8 px less height in landscape.
- The limits of phosh-switcher-cards apply here too.
- An update of `phosh` replaces the program. After an update: `status`, then `install` again.

## Environment

| | |
|---|---|
| Package | `phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production |
| Original `/usr/libexec/phosh` | sha256 `a6122daa18319e46…` |
| Source | [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) |

**On the phone:** one FLX1s, FuriOS 14 forky, since 2026-12-28: holding the bar in landscape works better, tried by hand. Since 2026-12-29, with the changes of 1.3: two rows of apps in the app switcher in landscape, cards fill their width, no on-screen keyboard behind Android apps. One case was corrected after that and tested on a PC only: the home bar pulled up slowly over an Android app. 1.4 on 2026-12-30: app switcher, home bar and screen rotation work, tried by hand. The two changes of 1.4 were not looked at one by one; the numbers for them are from the PC.  
**On a PC:** `prebuilt/phosh` under emulation: holding the bar in portrait and landscape over Linux windows and over a stand-in for an Android app, the search field of the app switcher with the keyboard, and the keyboard on the lock screen (portrait). An earlier build with a bar of 42 px also passed the tests for turning, the lock screen and the app switcher. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## For maintainers

`src/home.c`: the height of the bar follows the shape of the surface in `on_configure_event()`; margin, exclusive zone and progress use it instead of `PHOSH_HOME_BAR_HEIGHT`. `src/shell.c`: usable area in landscape. `src/stylesheet/common*.css`: position and size of the line. The offset is a constant in `src/home.h`. This is made for one display and not meant for upstream.
