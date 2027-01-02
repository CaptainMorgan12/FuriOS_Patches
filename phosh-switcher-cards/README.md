# phosh-switcher-cards

Apps in the app switcher stay upright when the phone is turned, and their pictures fill the cards. The screen follows quick turns, and the rotation lock keeps its setting.

**Works on:** FuriPhone FLX1s with FuriOS only. Made for and tested with [android-rotation](../android-rotation/) and [phoc-rotation-fixes](../phoc-rotation-fixes/).

**Problem:** phosh, the phone's interface, takes new pictures of all apps at every turn, but Android only redraws the app in front. With android-rotation installed, the cards of the other Android apps are therefore stretched or lie on their side. Without it, Android does not turn, and its apps stay narrow.

**Change:** phosh keeps two pictures of every open app, one in portrait and one in landscape, and shows the one that fits. They are taken while the app is in use and deleted when it is closed. No pictures are taken or shown while the phone is locked.

| | Without it | With it |
|---|---|---|
| Android apps in the app switcher after a turn | Stretched or on their side until they are used again | Upright at once, in every direction they were used in |
| Turn with the app switcher open | The pictures change after a moment | They change at once |
| Apps that need more height than landscape offers, for example all Android apps | Bars at both sides of the card | The picture fills the card, up to three times the usable height |
| On-screen keyboard open, for example for the search in the app switcher | The lower part of the cards is empty. It flashes when the keyboard closes | The pictures fill the cards |
| Top bar and home bar while the app switcher opens or closes over an app | Both show the bright wallpaper beside the dark app | They fade together with the app |
| Swipe over the cards that does not start straight | Nothing moves, or the app opens | The cards follow, from everywhere between the top bar and the search bar |
| Touched card | Frame and grey strip around the card, often also afterwards | Frame around the picture on a tap, while the finger rests and while the card is swiped up |
| Home bar held over an Android app | The on-screen keyboard opens unseen behind the app | It stays closed. For Linux apps it opens as before |
| Keyboard folded at a password prompt | Only "Cancel" can be left | The field or the home bar brings it back |
| Quick turns | The screen sometimes stays in the wrong direction | It follows the phone |
| Rotation lock in landscape | Sometimes lost after unlocking | It stays |

![Before, with only android-rotation installed: stretched Android apps in the app switcher. After: they are upright](../media/switcher-cards.png)

*Top: only android-rotation is installed. Bottom: with this patch and phoc-rotation-fixes as well. Recorded on a PC, 10 times slower.*

- An open on-screen keyboard closes when the app switcher opens or an Android app comes to the front. It stays open on the lock screen and under a password prompt.
- The cards of Android apps have no button to leave full screen. It had no effect there.

The patch replaces one program, `/usr/libexec/phosh`. [phosh-home-bar-landscape](../phosh-home-bar-landscape/) contains this patch and a higher home bar. Only one of the two can be installed.

## Install

The [menu](../README.md#install) installs it as entry "App switcher". Without the menu:

```sh
cd phosh-switcher-cards
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

It replaces [phosh-rotation-fixes](../phosh-rotation-fixes/) without an undo and contains its three fixes.

Then restart the phone; the script offers it. `sudo systemctl restart phosh.service` is quicker. It closes all apps, and the screen stays black for up to 15 seconds. The first new session may end at once and start again by itself. phosh is also the lock screen: unlock once after the restart to check it.

## Undo

```sh
sh patch.sh undo
```

FuriLabs' original comes back with the same restart. `sh patch.sh status` shows whether the patch is active.

**If the screen stays black,** the phone alone has no proven way back, because a restart starts the same file again. The script therefore checks before the installation that the new program starts. This safety net was not tried on a phone. Before restarting **only the shell**, run:

```sh
sudo systemd-run --unit=phosh-undo --on-active=5min sh "$PWD/patch.sh" undo --no-prompt
```

If all is well, stop it with `sudo systemctl stop phosh-undo.timer`. Otherwise the patch is undone after 5 minutes. With a black screen, wait 5 minutes, then restart the phone with the power button.

## Limits

- A card shows which app is open, not its present content.
- In a direction in which an app was never used, its card can lie on its side.
- An Android app that needs more than 3 seconds to draw can leave a wrong card until it is used again.
- A web page inside an app can have the size it had before the turn.
- An app without a picture for the current direction shows only its icon until the keyboard closes.
- The lowest part of fullscreen and Android apps is missing on the card: 94 px in portrait, 102 px in landscape.
- A password prompt over the open app switcher has no home bar.
- In landscape, the keyboard can cover the buttons of a long password prompt. Enter confirms, or the keyboard is folded.
- When the keyboard closes, the app switcher stays small for a moment, and its upper part can be missing in one frame. FuriOS does the same.
- Over fullscreen and Android apps, the home bar is a line with a soft shadow, without a background.
- A touch that moves more than 8 points no longer opens a card (FuriOS: 16).
- With the setting `glass-theme` of FuriOS, the bars beside an app have no tint of the wallpaper.
- With a hardware keyboard attached, a touch on a password field of phosh opens the on-screen keyboard too.
- An update of `phosh` replaces the program, see [FuriOS updates](../README.md#undo-and-furios-updates).

## Tests

On the phone, the versions since 1.4 ran as part of [phosh-home-bar-landscape](../phosh-home-bar-landscape/), which contains the same code. The number in brackets is the version that was tested.

| Test | FLX1s | PC (emulated) |
|---|---|---|
| Swipes over the cards like those of a thumb: slow, slanted start, arc of 10 to 20 degrees (1.9) | 2027-01-01: more reliable, no app opens by mistake | Portrait 59 of 59, landscape 32 of 32 follow, none opens an app. Swiped up: closed 4 of 4 |
| Black band above the home bar at a swipe (1.9, fullscreen apps 1.10) | 2027-01-01: no band, also over an Android app. No grey strip at a touched card | 0 of 20, over fullscreen apps 0 of 40 (versions before: all) |
| Bars while the app switcher opens or closes (1.8) | 2026-12-31: bars and app fade together | Frames with more than 5 % difference: home bar 0 to 2 (FuriOS: about 24), top bar 0 to 5 (about 35) |
| Home bar held, Android apps, lock screen, both directions (1.8) | - | 27 of 27 as expected |
| Cards while the keyboard is open (1.7) | 2026-12-31: filled. 2027-01-01: no flash | Frames with an empty part: portrait 0, except the one named under Limits (FuriOS: 22); landscape with large cards 0 |
| Keyboard at a password prompt (1.6) | 2027-01-01: it opens, also over the home screen. Search, lock and unlock | It opens after a PIN and stays open. In landscape, a short prompt is fully in sight (1.11) |
| Keyboard gone at a prompt, four causes (1.11) | 2027-01-01: the home bar folds and unfolds it. Landscape: "Cancel" with one tap | Back by field and home bar: 4 of 4 each (FuriOS, portrait: 1 and 0). Buttons: one tap, 40 of 40 |
| Cards in landscape (1.4) | 2026-12-29: filled, and corrected after the keyboard was open | App left during a turn: 0 of 12 half turned (before: 7 of 8), with a build before the final 1.4 |
| Cost, five windows (1.4) | - | 4.0 pictures per turn (before: 2.5). Memory grows from 343 to 351 MB in 100 turns (before: 349 MB) |
| Setting `glass-theme` of FuriOS | Works (reported 2027-01-01) | - |
| `patch.sh` | - | `install`, update, `undo` |

Most tests on the PC used the program of phosh-home-bar-landscape. The one in this folder passed the swipes from three places, the black band and the prompt, in portrait.

**Not tested:** the program in this folder on a phone, the prompts for Wi-Fi and administrator rights, a hardware keyboard.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production |
| Original `/usr/libexec/phosh` | sha256 `a6122daa18319e46…` |
| Source | [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) |

## For maintainers

`prebuilt/phosh` is built from this source plus 16 diffs, in this order:

1. [`overview-refresh.patch`](patches/overview-refresh.patch): `on_toplevel_changed()` in `src/overview.c` ignores changes while the overview is open, although the first picture was too early.
2. [`rotation-lock.patch`](patches/rotation-lock.patch): `on_lockscreen_manager_locked()` in `src/rotation-manager.c` does not reset `prelock_transform`. An old value survives an unlock with automatic rotation.
3. [`rotation-sensor.patch`](patches/rotation-sensor.patch): `on_monitor_configured()` in the same file does not read the sensor again. A new direction is dropped while a turn is still on its way.
4. [`switcher-cards.patch`](patches/switcher-cards.patch): `on_activity_resized()` in `src/overview.c` takes a picture of every window at every turn, also of windows with old content, and `phosh_activity_set_thumbnail()` in `src/activity.c` keeps only one. Now there is one for each direction.
5. [`spinner-locked.patch`](patches/spinner-locked.patch) (1.1): the waiting circle of a card stands still while the phone is locked.
6. [`card-width.patch`](patches/card-width.patch) (1.4, 1.5): the picture fills the width of the card, and the lower part is cut off.
7. [`android-fullscreen-button.patch`](patches/android-fullscreen-button.patch) (1.4): Android apps get no button to leave full screen.
8. [`later-pictures.patch`](patches/later-pictures.patch) (1.4, 1.5): a picture that was taken too early is taken again, for the app in front also 1.2 and 3.2 seconds after a turn.
9. [`android-no-osk.patch`](patches/android-no-osk.patch) (1.4): no on-screen keyboard behind Android apps.
10. [`prompt-keyboard.patch`](patches/prompt-keyboard.patch) (1.6): `fold_osk()` in `src/home.c` (number 8) ignored the lock screen and prompts. `src/password-entry.c` asks for the keyboard at a touch, because an enabled text input does not activate the input method again.
11. [`keyboard-pictures.patch`](patches/keyboard-pictures.patch) (1.7): `surface_fits()` in `src/activity.c` (number 4) compared sizes, but the card shrinks while the keyboard is open. Now the shape counts, and whether the picture is filled. None is taken while the keyboard is open; the app in front gets a new one 0.4 seconds later.
12. [`bars-fade.patch`](patches/bars-fade.patch) (1.8): `phosh_background_draw()` in `src/background.c` painted the wallpaper behind the bars, which switch between solid and transparent instead of fading. Now the color of the bars is there.
13. [`home-bar-background.patch`](patches/home-bar-background.patch) (1.9): the home bar in `src/home.c` has no background over maximized windows, because number 12 provides the color there.
14. [`card-touch.patch`](patches/card-touch.patch) (1.9): `HdySwipeTracker` in libhandy decides by the first movement, even of 1 px, and gives up for good. `src/overview.c` holds these events back until the touch has moved 8 points. `src/activity.c` draws the frame around the picture.
15. [`fullscreen-bar.patch`](patches/fullscreen-bar.patch) (1.10): it has none over fullscreen windows either, because phoc moves it before phosh has drawn it again.
16. [`prompt-home-bar.patch`](patches/prompt-home-bar.patch) (1.11): phoc raises the keyboard above a prompt, `src/home.c` now the home bar too. `src/system-modal-dialog.c` moves the prompt up in landscape, and its buttons leave the focus in the field.

Upstream phosh has the code of 1 to 3 too. These diffs also apply to 0.59.0 ([results](../phosh-rotation-fixes/README.md#tests)) and to upstream main (8aea911, 2026-12-24). With 0.59.0, number 4 needs a small change in `phosh_activity_set_thumbnail()`. The others were not tried there.
