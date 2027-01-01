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

It contains [phosh-switcher-cards](../phosh-switcher-cards/) 1.10 and takes its place, because both replace `/usr/libexec/phosh`. Each one installs over the other, no undo needed. Holding the home bar over an Android app does not open the keyboard, because Android has its own.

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

- Linux apps have 8 px less height in landscape.
- The limits of [phosh-switcher-cards](../phosh-switcher-cards/README.md#limits) apply here too. The wallpaper behind the home bar at a password prompt is there since 1.8.
- The patch was tried with the glove mode of the touch screen switched off. FuriOS switches it on at every start, and the touch screen then reported even fewer touches at the edge.
- An update of `phosh` replaces the program. Run `status`, then `install` again.

## Tests

| Version | FLX1s | PC (emulated) |
|---|---|---|
| 1.9 | 2027-01-01: no black band over an Android app at the start of a swipe | Black band above the home bar over fullscreen apps: see phosh-switcher-cards 1.10 |
| 1.8 | 2027-01-01: no black band at the start of a swipe, no grey strip below a touched card, more reliable swipes over the cards | Swipes over the cards, black band above the home bar: see phosh-switcher-cards 1.9 |
| 1.7 | 2026-12-31: bars and app fade together | See phosh-switcher-cards 1.8 |
| 1.6 | 2026-12-31: cards are filled while the keyboard is open | See phosh-switcher-cards 1.7 |
| 1.5 | 2026-12-31: password prompt opens the keyboard; app switcher, search, change to an Android app, lock and unlock. Found: empty part of the cards | Password prompt after a typed PIN: the keyboard opens. In landscape, the field is in sight above the split keyboard. More: phosh-switcher-cards 1.6 |
| 1.4 | 2026-12-30: app switcher, home bar and screen rotation | See phosh-switcher-cards 1.5 |
| 1.3 | 2026-12-29: two rows of apps in the app switcher in landscape, cards fill their width, no keyboard behind Android apps | Home bar held in both directions over Linux and Android apps, search field with the keyboard, keyboard on the lock screen in portrait |
| 1.3, slow swipe up over an Android app | - | Corrected after the test on the phone |
| 1.0 | 2026-12-28: holding the home bar in landscape works better | Turn, lock screen and app switcher, with a bar of 42 px |
| `patch.sh` | `install` | `install`, update, `undo` |

**Not tested:** on a phone, the cards at the moment the keyboard closes, the prompt in landscape and the Wi-Fi prompt. Also the higher bar with the glove mode on.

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
