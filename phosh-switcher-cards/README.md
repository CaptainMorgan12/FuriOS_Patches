# phosh-switcher-cards

Apps in the app switcher stay upright when the phone is turned, and their pictures fill the cards. The screen no longer gets stuck in the wrong direction, and the rotation lock keeps its setting.

**Works on:** FuriPhone FLX1s with FuriOS only. Made for and tested together with [android-rotation](../android-rotation/) and [phoc-rotation-fixes](../phoc-rotation-fixes/).

**The problem:** with android-rotation installed, Android apps in the background are stretched or lie on their side in the app switcher after the phone is turned. (Without it, Android does not turn at all, and its apps stay narrow.) The phone's interface (phosh) takes new pictures of all apps at every turn, but Android only redraws the app in front.

**What the patch does:** it keeps two pictures of every open app, one upright and one in landscape, and shows the one that fits. They are taken while the app is in use and deleted when it is closed. While the phone is locked, no pictures are taken or shown.

**Please note:** a card is meant to show which app is open, not what is in it right now.

| | Without it | With it |
|---|---|---|
| Android apps in the switcher after a turn | Stretched or on their side until they are used again | Upright at once, in every direction they have been used in |
| Turning while the switcher is open | The pictures change after a moment | They change at once |
| Apps that need more height than there is in landscape, for example Usage, Software, the form for a new contact and all Android apps | Bars at both sides of the card, of a different width for each app | The picture fills the card |
| Holding the home bar over an Android app | The on-screen keyboard opens unseen behind the app, although Android has its own | It stays closed. For Linux apps it opens as before |
| Turning quickly | The screen sometimes stays in the wrong direction | It follows the phone |
| Rotation lock in landscape | Sometimes lost after unlocking | It stays |

![Before, with only android-rotation installed: stretched Android apps in the switcher. After: they are upright](../media/switcher-cards.png)

*Top: only android-rotation is installed. Bottom: with this patch and phoc-rotation-fixes as well, which removes the black areas and the panel. Recorded on a PC, 10 times slower.*

**With a higher home bar:** [phosh-home-bar-landscape](../phosh-home-bar-landscape/) contains this patch and a higher home bar for landscape, for phones that need it. Only one of the two can be installed; in the menu it is an option of this patch.

The patch replaces one program, `/usr/libexec/phosh`. The new one, `prebuilt/phosh`, is built from the same source plus these nine diffs, in this order:

- [`patches/overview-refresh.patch`](patches/overview-refresh.patch), [`rotation-lock.patch`](patches/rotation-lock.patch), [`rotation-sensor.patch`](patches/rotation-sensor.patch): apps in the app switcher, the rotation lock, quick turns
- [`patches/switcher-cards.patch`](patches/switcher-cards.patch): two pictures per window; applies after `overview-refresh.patch`
- [`patches/spinner-locked.patch`](patches/spinner-locked.patch): the waiting circle of a card stands still while the phone is locked; applies after `switcher-cards.patch`
- [`patches/card-width.patch`](patches/card-width.patch): pictures fill the width of a card, new in 1.4, since 1.5 up to three times the usable height; applies after `spinner-locked.patch`
- [`patches/android-fullscreen-button.patch`](patches/android-fullscreen-button.patch): no button to leave full screen on the cards of Android apps, it did nothing there; new in 1.4
- [`patches/later-pictures.patch`](patches/later-pictures.patch): a picture that was taken too early is taken again, and the keyboard closes when the app switcher opens; new in 1.4, corrected in 1.5
- [`patches/android-no-osk.patch`](patches/android-no-osk.patch): no on-screen keyboard behind Android apps, new in 1.4

Lines with `-` are the original, lines with `+` are the patched version.

## Install

With the [menu](../README.md#install), entry "App switcher", or only this one:

```sh
cd phosh-switcher-cards
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

**If [phosh-rotation-fixes](../phosh-rotation-fixes/) is installed:** this patch contains its three fixes and replaces it, no undo needed.

Then restart the phone; the script offers it. Quicker is `sudo systemctl restart phosh.service`: it ends the session and closes all apps, the screen stays black for up to 15 seconds, and the first new session may end at once and start again by itself.

## Undo

```sh
sh patch.sh undo
```

Puts FuriLabs' original back, also if phosh-rotation-fixes was installed before, then the same restart.

If the screen stays black, the phone alone has no proven way back: a restart starts the same file again. The script therefore checks first that the new program starts at all. Safety net, not tried on a phone: before restarting **only the shell**, run

```sh
sudo systemd-run --unit=phosh-undo --on-active=5min sh "$PWD/patch.sh" undo --no-prompt
```

If all is well: `sudo systemctl stop phosh-undo.timer`, otherwise the patch is undone after 5 minutes. If the screen is black: wait 5 minutes, then restart the phone with the power button.

`sh patch.sh status` shows whether the patch is active.

## Limits

- A direction in which an app was never used: as before, its card (the picture in the switcher) can lie on its side until the app is used that way.
- The card can be older than what the app shows now. New pictures are taken only at certain moments, for example of the app in front when the switcher opens, when a window changes its title, or shortly after a turn.
- A web page inside an app can be shown on the card in the size it had before the turn.
- An Android app that needs more than 3 seconds to draw after it comes to the front can leave a wrong card until it is used again.

## Environment

| | |
|---|---|
| Package | `phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production |
| Original `/usr/libexec/phosh` | sha256 `a6122daa18319e46…` |
| Source | [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-25 and 26: PIN, lock and unlock; three Android apps used upright and in landscape; Android and Linux apps through all four directions. This was 1.0. The later changes have run there only as part of [phosh-home-bar-landscape](../phosh-home-bar-landscape/), not on their own. Confirmed that way on 2026-12-29: cards fill their width in landscape, cards of Linux apps correct themselves after the keyboard was open, no button to leave full screen on the cards of Android apps. 1.5 has run there in the same way, as part of phosh-home-bar-landscape 1.4 on 2026-12-30: the app switcher works, tried by hand. The two changes of 1.5 were not looked at one by one; the numbers for them are from the PC. The program in this folder has run on a PC only.  
**On a PC:** `prebuilt/phosh` under emulation, with stand-ins for Android, sensor and lock, up to 1.1. The changes of 1.4 were tested with the program of phosh-home-bar-landscape 1.3, which contains the same code; the one in this folder has passed the test of the on-screen keyboard in portrait. `patch.sh` itself has run only on a PC (emulated FuriOS).

| Measured on the PC, with 1.0 | only the first three diffs | this patch |
|---|---|---|
| wrong cards, directions the app was used in | 49 of 191 | 0 of 191 |
| wrong cards, directions never used | 15 of 25 | 15 of 25 |
| right card after a turn with the switcher open | about 370 ms | at once |
| pictures taken per turn, 8 windows, switcher closed | 9 | 1 |
| memory with 8 windows | 519 MiB | 526 MiB |

**New in 1.5:**

- Cards of windows that need up to three times the usable height fill their width too. An example is the form for a new contact in Contacts: it is about 650 points high, 2.1 times what is free in landscape. The limit was two times before.
- Corrected: with 1.4, a card of an Android app could lie on its side or upside down if it was swiped to in the app switcher, not tapped, and the phone was turned then. In a test on the PC this happened to 3 of 31 cards before, now to 0 of 31.

**New in 1.4** (1.2 and 1.3 were not published):

- Pictures fill the width of their card. Some apps insist on more height than there is in landscape, Usage 360 and Software 400 points; about 310 are free. The part that does not fit is not visible in the app, and now it is cut off in the card as well.
- If the on-screen keyboard is open, it closes when the app switcher opens, and the picture is taken again in full height.
- An Android app that is left while the phone turns keeps its earlier picture. In a test on the PC, 0 of 12 cards were half turned, 7 of 8 before. That is no proof that it never happens. The test was made shortly before the last change, which only concerns the keyboard.
- The app in front gets two more pictures, 1.2 and 3.2 seconds after a turn, for windows that need longer to redraw. In a test with five windows, 4.0 pictures per turn were taken instead of 2.5.
- No button to leave full screen on the cards of Android apps.
- Holding the home bar over an Android app does not open the on-screen keyboard, and an open one closes when an Android app comes to the front. In the app switcher and on the lock screen it opens as before. Tested on the PC in portrait; in landscape without the lock screen.

Memory, five windows, 100 turns and 20 openings of the app switcher, built for the PC from the same source: 343 MB at the start, 349 MB after 25 turns, 351 MB after 100. Before these changes: 343, 349 and 349 MB.

**Corrected in 1.1:** with 1.0, if an app opened while the phone was locked, the waiting circle on its card kept turning unseen behind the lit lock screen: about 15 % CPU on the PC, now 0 to 1 %.

## Good to know

- The picture on a card is from an earlier moment while the app was in use. It is not renewed every time something changes in there. Android only draws the app in front, so a fresh picture of the others is not possible. A tap on the card opens the app with its current content.
- phosh is also the lock screen: unlock once right after the restart to see that all is well.
- `dpkg -V phosh` reports the file as changed. An update of `phosh` replaces it.
- Another version of the package: the script stops. `--force` installs anyway, after a backup; the program may then not start.

## For maintainers

[FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c). Cause: `src/overview.c` `on_activity_resized()` takes a picture of every window at every turn, those in the background still have their old content in the new direction; `src/activity.c` `phosh_activity_set_thumbnail()` keeps only one. The three older faults: `src/rotation-manager.c` `on_lockscreen_manager_locked()`: `prelock_transform` is not reset, so an old value survives an unlock with automatic rotation; `on_monitor_configured()`: the sensor is not looked at again, so a new direction is dropped while a turn is still on its way; `src/overview.c` `on_toplevel_changed()`: ignored while the overview is open, although the first picture was taken before the app had redrawn. Upstream phosh has the same code in all three places. These three diffs also apply to 0.59.0 and to upstream main (8aea911, 2026-12-24) as they are; results with 0.59.0 on a PC are in [phosh-rotation-fixes](../phosh-rotation-fixes/). For 0.59.0 `switcher-cards.patch` needs a small change in `phosh_activity_set_thumbnail()`; the other three of 1.0 apply as they are. The diffs added since then were not tried there.
