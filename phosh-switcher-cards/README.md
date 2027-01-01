# phosh-switcher-cards

Apps in the app switcher stay upright when the phone is turned, and their pictures fill the cards. The screen follows quick turns, and the rotation lock keeps its setting.

**Works on:** FuriPhone FLX1s with FuriOS only. Made for and tested with [android-rotation](../android-rotation/) and [phoc-rotation-fixes](../phoc-rotation-fixes/).

**Problem:** phosh, the phone's interface, takes new pictures of all apps at every turn, but Android only redraws the app in front. With android-rotation installed, the cards of the other Android apps are therefore stretched or lie on their side. Without it, Android does not turn, and its apps stay narrow.

**Change:** phosh keeps two pictures of every open app, one in portrait and one in landscape, and shows the one that fits. They are taken while the app is in use and deleted when it is closed. No pictures are taken or shown while the phone is locked.

| | Without it | With it |
|---|---|---|
| Android apps in the app switcher after a turn | Stretched or on their side until they are used again | Upright at once, in every direction they were used in |
| Turn with the app switcher open | The pictures change after a moment | They change at once |
| Apps that need more height than landscape offers, for example Usage, Software and all Android apps | Bars at both sides of the card | The picture fills the card, up to three times the usable height |
| On-screen keyboard open, for example for the search in the app switcher | The lower part of the cards is empty. It flashes when the keyboard closes | The pictures fill the cards |
| Top bar and home bar while the app switcher opens or closes over an app | Both show the bright wallpaper beside the dark app | They fade together with the app |
| Swipe over the cards that does not start straight | Nothing moves, or the app opens | The cards follow, from everywhere between the top bar and the search bar |
| Touched card | Frame and grey strip around the card, often also afterwards | Frame around the picture on a tap, while the finger rests and while the card is swiped up |
| Home bar held over an Android app | The on-screen keyboard opens unseen behind the app | It stays closed. For Linux apps it opens as before |
| Password prompt of the keyring, field touched while the keyboard is folded | The keyboard stays folded | It opens |
| Quick turns | The screen sometimes stays in the wrong direction | It follows the phone |
| Rotation lock in landscape | Sometimes lost after unlocking | It stays |

![Before, with only android-rotation installed: stretched Android apps in the app switcher. After: they are upright](../media/switcher-cards.png)

*Top: only android-rotation is installed. Bottom: with this patch and phoc-rotation-fixes as well. Recorded on a PC, 10 times slower.*

- An open on-screen keyboard closes when the app switcher opens or an Android app comes to the front. It stays open on the lock screen and under a password prompt.
- No pictures are taken while the keyboard is open. The app in front gets a new one 0.4 seconds after it has closed.
- The cards of Android apps have no button to leave full screen. It had no effect there.
- The app in front gets two more pictures, 1.2 and 3.2 seconds after a turn, for windows that redraw late.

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

- A card shows which app is open, not its present content. New pictures are taken only at certain moments, for example when the app switcher opens, when a window changes its title, or shortly after a turn.
- If an app was never used in a direction, its card can lie on its side there.
- The cards have the shape of a maximized window. Of fullscreen and Android apps, the lowest 94 px are missing in portrait and 102 px in landscape.
- The part of a window that does not fit on the screen is cut off on the card too. About 310 points are free in landscape. Usage needs 360, Software 400, and the form for a new contact about 650.
- An app without a picture for the current direction shows only its icon until the keyboard closes, for example if it started while the keyboard was open.
- When the keyboard closes, the app switcher stays small for a moment. Its upper part can be missing in one frame. FuriOS has both effects too.
- Over fullscreen and Android apps, the home bar is only a line with a soft shadow. Pulled out from the top edge, the top bar has its background there, the home bar does not.
- At a password prompt, the keyboard pushes the home bar up. Since 1.9, the wallpaper shows through behind the bar there, in a strip of 30 px above the keyboard.
- A touch that moves more than 8 points no longer opens a card. On FuriOS the limit is 16 points.
- With the setting `glass-theme` of FuriOS, the bars beside an app no longer have a tint of the wallpaper.
- A web page inside an app can be shown on the card in the size it had before the turn.
- An Android app that needs more than 3 seconds to draw can leave a wrong card until it is used again.
- With a hardware keyboard attached, a touch on a password field of phosh opens the on-screen keyboard too.
- An update of `phosh` replaces the program. Run `status`, then `install` again. `dpkg -V phosh` reports the file as changed.
- The script stops at another version of the package. `--force` installs anyway, after a backup. The program may then not start.

## Tests

The versions since 1.4 ran on the phone as part of phosh-home-bar-landscape, which contains the same code.

| Version | FLX1s | PC (emulated) |
|---|---|---|
| 1.10, black band above the home bar over a dark and a white fullscreen app, 40 swipes, both directions | 2027-01-01: no band over an Android app (home bar 1.9) | 0 of 40 (1.9: 40 of 40, for 74 to 212 ms) |
| 1.9, thumb-like swipes over the cards: slow, slanted start, arc of 10 to 20 degrees | 2027-01-01: more reliable (home bar 1.8) | Portrait: 59 of 59 follow, none opens an app (1.8: 12, 7). Landscape: 32 of 32, none (1.8: 8, 12) |
| 1.9, card swiped up in the same way | - | Closed 4 of 4 (1.8: 3 of 4) |
| 1.9, black band above the home bar, 20 short swipes, both directions | 2027-01-01: no band, no grey strip below a touched card (home bar 1.8) | 0 of 20 (1.8: 20 of 20) |
| 1.8, app opened from the app switcher, ten times: frames in which a bar differs by more than 5 % from the app | 2026-12-31: bars and app fade together (home bar 1.7) | Home bar 0 to 2 (1.7 and FuriOS: about 24). Top bar 0 to 5 (about 35) |
| 1.8, app switcher held 50, 200 and 600 px up | - | Both bars have the same share of the wallpaper as the app: 10, 35 and 78 % (1.7: always 100 %) |
| 1.8, home bar held, Android apps, lock screen, both directions | - | 27 of 27 as expected |
| 1.7, frames in which a card has an empty part: search opened, app switcher pulled down fully and a little, two apps | 2026-12-31: cards are filled while the keyboard is open (home bar 1.6) | Portrait: 0, except the frame named under Limits (1.6: 28, FuriOS: 22). Landscape, large cards: 0 (1.6: 7) |
| 1.6, window opens behind a password prompt or the lock screen | 2026-12-31: password prompt opens the keyboard (home bar 1.5) | Keyboard folded: 0 of 12 (1.5: 12 of 12, FuriOS: 0 of 12) |
| 1.6, password field touched, keyboard folded | - | It opens, in portrait and landscape. In portrait, it stayed folded with 1.5 and FuriOS |
| 1.5 | 2026-12-30: app switcher (home bar 1.4) | Wrong cards after a swipe without a tap and a turn: 0 of 31 (1.4: 3 of 31) |
| 1.4 | 2026-12-29: cards fill their width and are corrected after the keyboard was open (home bar 1.3) | Half turned cards of apps left during a turn: 0 of 12 (before: 7 of 8) |
| 1.4, cost | - | Five windows: 4.0 pictures per turn (before: 2.5). Memory grows from 343 to 351 MB in 100 turns (before: 349 MB) |
| 1.1 | - | Waiting circle of a card behind the lock screen: 0 to 1 % CPU (1.0: about 15 %) |
| 1.0 | 2026-12-25 and 26: PIN, lock and unlock; Android and Linux apps in all four directions | Table below |
| `patch.sh` | - | `install`, update, `undo` |

| Measured with 1.0 | Only the first three diffs | This patch |
|---|---|---|
| Wrong cards, directions the app was used in | 49 of 191 | 0 of 191 |
| Wrong cards, directions never used | 15 of 25 | 15 of 25 |
| Right card after a turn with the app switcher open | About 370 ms | At once |
| Pictures taken per turn, 8 windows, app switcher closed | 9 | 1 |
| Memory with 8 windows | 519 MiB | 526 MiB |

The test of half turned cards was made before the last change of 1.4, which only concerns the keyboard.

**Not tested:** the program in this folder on a phone, the home bar with `glass-theme`, on a phone the cards at the moment the keyboard closes and the prompt in landscape, the prompts for Wi-Fi and administrator rights, a hardware keyboard.

At a password prompt, the keyboard cannot be closed by hand. A touch on the field is only needed if it closes for another reason, and was tested on the PC only.

Most tests on the PC used the program of phosh-home-bar-landscape, with the same code. The one in this folder passed the tests of 1.9 and 1.10 in portrait: swipes from three places and the black band.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production |
| Original `/usr/libexec/phosh` | sha256 `a6122daa18319e46…` |
| Source | [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) |

## For maintainers

`prebuilt/phosh` is built from this source plus 15 diffs, in this order:

1. [`overview-refresh.patch`](patches/overview-refresh.patch): `on_toplevel_changed()` in `src/overview.c` ignores changes while the overview is open, although the first picture was taken before the app had redrawn.
2. [`rotation-lock.patch`](patches/rotation-lock.patch): `on_lockscreen_manager_locked()` in `src/rotation-manager.c` does not reset `prelock_transform`. An old value survives an unlock with automatic rotation.
3. [`rotation-sensor.patch`](patches/rotation-sensor.patch): `on_monitor_configured()` in the same file does not read the sensor again. A new direction is dropped while a turn is still on its way.
4. [`switcher-cards.patch`](patches/switcher-cards.patch): `on_activity_resized()` in `src/overview.c` takes a picture of every window at every turn, also of windows with old content. `phosh_activity_set_thumbnail()` in `src/activity.c` keeps only one. The patch keeps one for each direction.
5. [`spinner-locked.patch`](patches/spinner-locked.patch) (1.1): the waiting circle of a card stands still while the phone is locked.
6. [`card-width.patch`](patches/card-width.patch) (1.4, 1.5): the picture fills the width of the card, and the lower part is cut off.
7. [`android-fullscreen-button.patch`](patches/android-fullscreen-button.patch) (1.4): Android apps get no button to leave full screen.
8. [`later-pictures.patch`](patches/later-pictures.patch) (1.4, 1.5): a picture that was taken too early is taken again.
9. [`android-no-osk.patch`](patches/android-no-osk.patch) (1.4): no on-screen keyboard behind Android apps.
10. [`prompt-keyboard.patch`](patches/prompt-keyboard.patch) (1.6): `fold_osk()` in `src/home.c`, added by number 8, ignored the lock screen and prompts. `src/password-entry.c` asks for the keyboard at a touch, because a text input that is enabled already does not activate the input method again.
11. [`keyboard-pictures.patch`](patches/keyboard-pictures.patch) (1.7): `surface_fits()` in `src/activity.c`, added by number 4, compared the size of a picture with the card. The card shrinks while the keyboard is open, so whole pictures were replaced by pictures of the low window. Now the shape counts, and whether the picture is filled.
12. [`bars-fade.patch`](patches/bars-fade.patch) (1.8): `phosh_background_draw()` in `src/background.c` painted the wallpaper behind the bars too. The background of the app switcher fades above that, but the bars switch between solid and transparent. Now the color of the bars is there.
13. [`home-bar-background.patch`](patches/home-bar-background.patch) (1.9): the home bar in `src/home.c` has a background only over fullscreen windows and those that are not maximized. Elsewhere number 12 already provides the color.
14. [`card-touch.patch`](patches/card-touch.patch) (1.9): `HdySwipeTracker` in libhandy decides by the first movement, even of 1 px, and gives up for good. `src/overview.c` holds these events back until the touch has moved 8 points. `src/activity.c` draws the frame around the picture.
15. [`fullscreen-bar.patch`](patches/fullscreen-bar.patch) (1.10): phoc shows the home bar over a fullscreen window and moves it before phosh has drawn it again. So it has no background there either.

Upstream phosh has the code of 1 to 3 too. These three diffs also apply to 0.59.0 and to upstream main (8aea911, 2026-12-24). [phosh-rotation-fixes](../phosh-rotation-fixes/) has the results with 0.59.0. There, `switcher-cards.patch` needs a small change in `phosh_activity_set_thumbnail()`. The others were not tried.
