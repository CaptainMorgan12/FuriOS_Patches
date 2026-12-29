# phosh-switcher-cards

Apps in the app switcher stay upright when you turn the phone. The screen no longer gets stuck in the wrong direction, and the rotation lock keeps its setting.

**Works on:** FuriPhone FLX1s with FuriOS only. Made for and tested together with [android-rotation](../android-rotation/) and [phoc-rotation-fixes](../phoc-rotation-fixes/).

**The problem:** with android-rotation installed, Android apps in the background are stretched or lie on their side in the app switcher after you turn the phone. (Without it, Android does not turn at all, and its apps stay narrow.) The phone's interface (phosh) takes new pictures of all apps at every turn, but Android only redraws the app in front.

**What the patch does:** it keeps two pictures of every open app, one upright and one in landscape, and shows the one that fits. They are taken while you use the app and deleted when you close it. While the phone is locked, no pictures are taken or shown.

**Please note:** a card is meant to show which app is open, not what is in it right now.

| | Without it | With it |
|---|---|---|
| Android apps in the switcher after a turn | Stretched or on their side until you use them again | Upright at once, in every direction you have used them in |
| Turning while the switcher is open | The pictures change after a moment | They change at once |
| Turning quickly | The screen sometimes stays in the wrong direction | It follows the phone |
| Rotation lock in landscape | Sometimes lost after unlocking | It stays |

![Before, with only android-rotation installed: stretched Android apps in the switcher. After: they are upright](../media/switcher-cards.png)

*Top: only android-rotation is installed. Bottom: with this patch and phoc-rotation-fixes as well, which removes the black areas and the panel. Recorded on a PC, 10 times slower.*

**Choose one:** this patch already contains the three fixes of [phosh-rotation-fixes](../phosh-rotation-fixes/). [phosh-home-bar-landscape](../phosh-home-bar-landscape/) contains this patch and a higher home bar for landscape. Install only one of the three.

The patch replaces one program, `/usr/libexec/phosh`. The new one, `prebuilt/phosh`, is built from the same source plus these five diffs:

- [`patches/overview-refresh.patch`](patches/overview-refresh.patch), [`rotation-lock.patch`](patches/rotation-lock.patch), [`rotation-sensor.patch`](patches/rotation-sensor.patch): the same as in phosh-rotation-fixes
- [`patches/switcher-cards.patch`](patches/switcher-cards.patch): two pictures per window; applies after `overview-refresh.patch`
- [`patches/spinner-locked.patch`](patches/spinner-locked.patch): the waiting circle of a card stands still while the phone is locked; applies after `switcher-cards.patch`

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd phosh-switcher-cards
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

**Instead of phosh-rotation-fixes, not in addition.** Either one installs over the other, no undo needed. To go back to phosh-rotation-fixes use its revision 1.1 or newer; the script of 1.0 does not know this patch and stops.

Then restart the phone; the script offers it. Quicker is `sudo systemctl restart phosh.service`: it logs you out and closes all apps, the screen stays black for up to 15 seconds, and the first new session may end at once and start again by itself.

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

- A direction in which an app was never used: as before, its card (the picture in the switcher) can lie on its side until you use the app that way.
- The card can be older than what the app shows now. New pictures are taken only at certain moments, for example of the app in front when the switcher opens, or when a window changes its title.
- An Android app that needs more than 3 seconds to draw after it comes to the front can leave a wrong card until it is used again.

## Environment

| | |
|---|---|
| Package | `phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production |
| Original `/usr/libexec/phosh` | sha256 `a6122daa18319e46…` |
| Source | [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-25 and 26: PIN, lock and unlock; three Android apps used upright and in landscape; Android and Linux apps through all four directions. This was 1.0. The change of 1.1 has run there since 2026-12-28 as part of [phosh-home-bar-landscape](../phosh-home-bar-landscape/), not on its own.  
**On a PC:** `prebuilt/phosh` under emulation, with stand-ins for Android, sensor and lock. `patch.sh` itself has run only on a PC (emulated FuriOS).

| Measured on the PC | phosh-rotation-fixes | this patch |
|---|---|---|
| wrong cards, directions the app was used in | 49 of 191 | 0 of 191 |
| wrong cards, directions never used | 15 of 25 | 15 of 25 |
| right card after a turn with the switcher open | about 370 ms | at once |
| pictures taken per turn, 8 windows, switcher closed | 9 | 1 |
| memory with 8 windows | 519 MiB | 526 MiB |

**1.1 instead of 1.0:** with 1.0, if an app opened while the phone was locked, the waiting circle on its card kept turning unseen behind the lit lock screen: about 15 % CPU on the PC, now 0 to 1 %.

## Good to know

- The picture on a card is from an earlier moment while you were using the app. It is not renewed every time something changes in there. Android only draws the app in front, so a fresh picture of the others is not possible. Tap the card, and you see the current content.
- phosh is also the lock screen: unlock once right after the restart to see that all is well.
- `dpkg -V phosh` reports the file as changed. An update of `phosh` replaces it.
- Another version of the package: the script stops. `--force` installs anyway, after a backup; the program may then not start.

## For maintainers

[FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c). Cause: `src/overview.c` `on_activity_resized()` takes a picture of every window at every turn, those in the background still have their old content in the new direction; `src/activity.c` `phosh_activity_set_thumbnail()` keeps only one. For 0.59.0 `switcher-cards.patch` needs a small change in `phosh_activity_set_thumbnail()`; the other three apply as they are.
