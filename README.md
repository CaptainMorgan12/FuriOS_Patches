# FuriOS_Patches

Fixes for the FuriPhone FLX1s with FuriOS. Android apps turn with the phone, the screen turns without glitches, and the keyboard leaves more room for the text. In most Linux apps, the cursor stays visible. Apps taller than the screen in landscape can be pulled into sight. Mobile signal and Wi-Fi work reliably, and Firefox shows more of a website in landscape.

![The app switcher while the phone is turned to landscape and back, before and after the patches, 10 times slower](media/rotation.webp)

*The phone is turned with the app switcher open, 10 times slower. Left: FuriOS. Right: with [android-rotation](android-rotation/), [phoc-rotation-fixes](phoc-rotation-fixes/) and [phosh-switcher-cards](phosh-switcher-cards/). As video: [before](media/rotation-before.mp4), [after](media/rotation-after.mp4).*

<details>
<summary>Four moments as a picture</summary>

![Before: black areas, narrow Android apps and a panel that sweeps over the screen. After: none of these](media/rotation.png)

</details>

The recording was made on a PC that emulates FuriOS, with the same programs as on the phone. A stand-in replaces Android, and the apps are drawn. A real phone turns faster, and its timing can differ.

<img src="media/tall-window.webp" width="460" alt="A mail form that is taller than the screen, in landscape. Above, FuriOS: the lower part is cut off, and the cursor is hidden when the keyboard opens. Below, with the patch: the finger pulls the last line into sight, and the cursor stays visible above the keyboard">

*A window that is taller than the screen, at real speed. Top: FuriOS. Bottom: with [phoc-rotation-fixes](phoc-rotation-fixes/README.md#windows-taller-than-the-screen). Both with keyboard-lower-split. The circle marks the finger. Recorded on a PC like the animation above.*

![The on-screen keyboard in landscape. Left: FuriOS, the keyboard hides the text field. Right: lower and split, the text field is visible, word suggestions in two columns](media/keyboard-landscape.png)

![Number pad in landscape and portrait. Left: FuriOS. Right: lower, in landscape split](media/keyboard-number-pad.png)

*The on-screen keyboard with word suggestions, and the number pad for PIN fields. Left: FuriOS. Right: with [keyboard-lower-split](keyboard-lower-split/). More pictures: [All layouts](keyboard-lower-split/README.md#all-layouts).*

A menu shows, installs and removes the ten patches and two options: [Install](#install).

**Unofficial, without any warranty.** FuriLabs has neither made nor checked these patches. They were tested on one FLX1s with the versions listed below. Other versions may work too.

**How they were made:** with the help of an AI (large language model). A person set the requirements, made the decisions and tested the results on a real FLX1s. Automated tests ran on a PC that emulates FuriOS.

## Problems and the patch for each

The numbers are the same as in the menu. A patch with two folders is installed and removed as one.

| No. | Patch | Without it | With it | Restart |
|---|---|---|---|---|
| 1 | **Screen rotation** ([phoc-rotation-fixes](phoc-rotation-fixes/) 1.5) | Parts of the screen are black during a turn. Bars stay over Android apps. The keyboard hides the text cursor. Tall windows are cut off | The last picture stays until all is redrawn. The cursor stays visible in most Linux apps. Tall windows can be pulled into sight | Phone or shell |
| 2 | **App switcher** ([phosh-switcher-cards](phosh-switcher-cards/) 1.10) | The screen gets stuck in the wrong direction, and the rotation lock is lost. With number 3, cards of Android apps are stretched | Direction and lock are right. Cards are upright and filled | Phone or shell |
| 3 | **Android rotation** ([android-rotation](android-rotation/) 1.2, [andromeda-composer-watchdog](andromeda-composer-watchdog/) 1.0) | Android apps are cut off after a turn. Android sometimes has no internet, because FuriOS stops its display program (composer) | Android fills the screen in every direction and looks sharp. The composer keeps running | Phone. Android has to be off |
| 4 | **Android autostart** ([android-autostart-wait-for-keyboard](android-autostart-wait-for-keyboard/) 1.0) | The phone's interface can crash while the password is typed after a restart | Android waits until the typing is finished | None |
| 5 | **Split keyboard** ([keyboard-lower-split](keyboard-lower-split/) 1.5) | In landscape, the keyboard hides the text field. It closes in the terminal at a turn | Lower, and split in landscape. All terminal keys are in sight. It stays open at a turn | None |
| 6 | **Mobile signal** ([ofono2mm-signal-icon](ofono2mm-signal-icon/) 1.0, [signal-strength-scale](signal-strength-scale/) 1.0) | The signal and "4G" icons are sometimes missing after a restart. One bar although LTE works well | The icons always appear, and the bars match the signal | Phone |
| 7 | **Wi-Fi** ([wifi-dhcp-broadcast](wifi-dhcp-broadcast/) 1.0, [wifi-first-with-vpn](wifi-first-with-vpn/) 1.0) | Wi-Fi connects only after many tries. With a VPN, mobile data is used although Wi-Fi is connected | It connects at the first try and is used before mobile data | Phone |
| 8 | **Small wallpapers** ([lean-wallpapers](lean-wallpapers/) 1.0) | GNOME's wallpapers have 4096 x 4096 pixels and take up to 256 MB of memory | The same pictures in the size of the screen, about 10 MB | None |
| 9 | **Weather landscape** ([weather-landscape](weather-landscape/) 1.0) | In landscape, the lower part of GNOME Weather cannot be reached | The page scrolls up and down | None |
| 10 | **Firefox tabs** ([firefox-landscape-tabs](firefox-landscape-tabs/) 1.0) | The row of tabs takes height in landscape. In portrait, one tab is in sight | Landscape: a list at the right, 269 instead of 224 points for websites. Portrait: about 2.2 tabs | Firefox |

**Options, only for some phones:**

| No. | Option | Without it | With it | Restart |
|---|---|---|---|---|
| 2b | **Higher home bar** ([phosh-home-bar-landscape](phosh-home-bar-landscape/) 1.9) | On some phones, holding the home bar in landscape does not open the keyboard | The bar is higher in landscape and easier to hold. Contains number 2 | Phone or shell |
| 6b | **Band 71** ([ofono2mm-band-71](ofono2mm-band-71/) 1.0) | LTE band 71 (North America) is never used | It can be switched on | Phone, then `enable` |

All patches are made for the FLX1s, except lean-wallpapers. That one works on any Debian-based phone with GNOME or Phosh. Numbers 3 and 4 need Andromeda, the Android of FuriOS, and do not work with plain Waydroid.

## Install

Switch Android off in Settings > Android: first "Auto start", then Android. Then run in the terminal of the phone:

```sh
wget -O main.zip https://github.com/CaptainMorgan12/FuriOS_Patches/archive/refs/heads/main.zip
unzip -qo main.zip
sh FuriOS_Patches-main/patches.sh
```

Unpacking installs nothing. The last line starts the menu and asks for the password. Enter `a`, and restart the phone at the end. Then hold the phone upright and switch Android on again.

If Android is still on, only one half of number 3 is installed, and the menu says what is missing. Switch Android off and enter `3`.

| State in the menu | Meaning |
|---|---|
| `ok` | Installed and up to date |
| `reboot` | Installed, active after a restart |
| `update` | Older version, damaged, put in place by hand, or replaced by a FuriOS update |
| `new` | Not installed |
| `1 of 2` | One of its two folders is installed. The missing one is named below the table |
| `option` | Optional, only for some phones |
| `!` | Not possible now. The reason is below the table |

| Input | Effect |
|---|---|
| `a` | Installs what is missing, except the options, and updates the rest |
| `u` | Updates only what is installed |
| `3` or `3 5` | Installs or updates only these numbers |
| `2b` or `6b` | Installs this option |
| `r 3` | Removes number 3 and its option. The original files come back |
| `r 2b` | Removes only the option |
| `c` | Checks again |
| `q` | Quits. If a restart is needed, it asks once |

`u` is shown if something can be updated, and `a` if something is missing. The option 2b contains number 2 and takes its place. `a`, `u` and `2` then keep it up to date.

**Later updates:** run the same three lines again and enter `u`. `a` also adds new patches. [CHANGELOG.md](CHANGELOG.md) lists what has changed.

**Without the menu,** the commands take the names of the folders:

```sh
sh FuriOS_Patches-main/patches.sh status                         # shows the state, changes nothing
sh FuriOS_Patches-main/patches.sh install --all                  # like "a"
sh FuriOS_Patches-main/patches.sh install wifi-dhcp-broadcast    # only this folder
sh FuriOS_Patches-main/patches.sh undo wifi-dhcp-broadcast
```

Every folder also has its own `patch.sh` with `check`, `install`, `status` and `undo`. The scripts need their whole folder. `git clone https://github.com/CaptainMorgan12/FuriOS_Patches.git` needs a version of git that supports SHA-256 repositories.

- The scripts save the original files in `/var/lib/furios-patches` before they change them.
- They stop if the version on the phone does not fit. Text files are still patched if every line fits. Complete programs need `--force`, which makes a backup first.
- `--no-prompt` skips the question about the restart.

## Good to know

- **Android rotation needs both of its folders.** Without andromeda-composer-watchdog, FuriOS stops this composer too. Numbers 1 and 2 remove the black areas and correct the cards in the app switcher.
- **App switcher and higher home bar replace the same file.** One of the two is installed at a time. Each one installs over the other.
- **phosh-rotation-fixes is contained in number 2.** Where it is installed, the menu shows `update` and replaces it. [Its folder](phosh-rotation-fixes/) stays.
- **A card in the app switcher shows which app is open,** not its present content.
- **keyboard-lower-split needs phoc-rotation-fixes 1.2 or newer,** if that patch is installed. With 1.1 the screen can stay in landscape while the keyboard is open.
- **Android can be upside down in landscape after a FuriOS update.** [android-rotation](android-rotation/README.md#limits) has the command for this.
- All other patches are independent of each other.

## Undo and FuriOS updates

`r` in the menu, or `sh patch.sh undo` in the folder of a patch, puts the original files back.

A FuriOS update can replace a patched file. The old fault then returns, and nothing else breaks. Start the menu after an update and enter `u`. With android-rotation, switch Android off before a FuriOS update.

| Patch | At a FuriOS update |
|---|---|
| android-rotation, android-autostart-wait-for-keyboard, wifi-dhcp-broadcast, wifi-first-with-vpn, lean-wallpapers | Stays |
| firefox-landscape-tabs | Should stay, because its files belong to no package. Not tried |
| signal-strength-scale | Stays, or the update asks |
| All others | Can be replaced |

## What was tested

The README of every folder lists its tests. "Emulated" means that the programs of FuriOS ran on a PC, without the kernel, screen, graphics chip and modem of the phone.

| Component | Version | FLX1s | PC |
|---|---|---|---|
| FuriOS | forky, VERSION 14.0, kernel 4.19.325-furiphone-radon | Yes | Packages and files, emulated |
| phoc | 0.58.0-1+furios1 (998aaee) | Yes | Emulated, and built from the same source |
| phosh | 0.58.0-1+furios0 (bf5f21f) | Yes | Emulated |
| phosh and phoc | 0.59, with and without the source patches that fit | No | Built from Debian's source |
| Composer of Android | Android image 20-20250417 | Yes | Emulated, without a real Android |
| Andromeda | 2.0.3 (92a235f) | Yes | Files only |
| ofono2mm | 1.9.1 (82d43ea) | Yes | Without a real modem |
| Keyboard (phosh-osk-stevia) | 0.57.0-2 | Yes | Emulated |
| gnome-backgrounds | 51 | Yes | Yes, with two updates |
| GNOME Weather | 50.0-3 | Yes | Layout, with stand-ins for the forecast |
| Firefox | 151.0.4-1 | Yes | Without a visible window |

| Script | FLX1s | PC (emulated) |
|---|---|---|
| `patch.sh` | `install` of all in earlier versions, except phosh-switcher-cards, phosh-rotation-fixes, weather-landscape and firefox-landscape-tabs | `install` and `undo` of all |
| `patches.sh` 2.1 | 2026-12-31: `u`, then a restart | `u` from the version before, removal, ten entries on a narrow screen |
| `patches.sh` 2.0 | The table, with everything installed | New, partly installed, older and damaged files, Android on, removal of every number |
| `patches.sh` 1.2 | `a`, and installing by number | - |

**Not tested:** `undo` on a phone, and on the PC the state `reboot` and the question about the restart. Since 1.4, phosh-switcher-cards ran on the phone only as part of phosh-home-bar-landscape.

On that phone most files were already in place by hand, so the scripts mainly took them over.

## Environment

FuriPhone FLX1s, FuriOS forky, VERSION 14.0. FuriLabs' packages end in `.forky.production`.

| Component | Version | Source, commit |
|---|---|---|
| Kernel | 4.19.325-furiphone-radon, package 4.19.325+furios10+git20261207012442 | [linux-furiphone-radon@e408400](https://github.com/FuriLabs/linux-furiphone-radon/commit/e408400) |
| Device adaptation | adaptation-furiphone-radon, adaptation-radon-configs 1.5.1+git20261127221754 | [adaptation-furiphone-radon@193c5f8](https://github.com/FuriLabs/adaptation-furiphone-radon/commit/193c5f8) |
| phoc | 0.58.0-1+furios1+git20261008230537 | [phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaee), upstream [World/Phosh/phoc](https://gitlab.gnome.org/World/Phosh/phoc) |
| wlroots | 0.17.4-1+furios6+git20260923222411 | [wlroots@9cdb7a0](https://github.com/FuriLabs/wlroots/commit/9cdb7a0) |
| phosh | 0.58.0-1+furios0+git20261019163634 | [phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f), upstream [World/Phosh/phosh](https://gitlab.gnome.org/World/Phosh/phosh) |
| Keyboard | phosh-osk-stevia 0.57.0-2 | [World/Phosh/stevia](https://gitlab.gnome.org/World/Phosh/stevia) |
| ofono2mm | 1.9.1+git20261030202047 | [ofono2mm@82d43ea](https://github.com/FuriLabs/ofono2mm/commit/82d43ea) |
| dbus-fast | python3-dbus-fast 4.3.0-1+furios0+git20260528004049 | [dbus-fast@cd9c719](https://github.com/FuriLabs/dbus-fast/commit/cd9c719) |
| Firefox | 151.0.4-1, with mobile-config-firefox-furios | [mobile-config-firefox-furios@4ff3089](https://github.com/FuriLabs/mobile-config-firefox-furios/commit/4ff3089) |
| GNOME Weather | 50.0-3, from Debian | [gnome-weather 50.0](https://gitlab.gnome.org/GNOME/gnome-weather/-/tree/50.0) |
| oFono | 1.29+git8-12+git20260928214003 | [ofono@45d1d49](https://github.com/FuriLabs/ofono/commit/45d1d49) |
| oFono binder plugin | 1.1.28-2+git20261111201117 | [ofono-binder-plugin@d89ff56](https://github.com/FuriLabs/ofono-binder-plugin/commit/d89ff56) |
| NetworkManager | 1.58.1-1+furios0+git20261002002226 | [network-manager@46b81fe](https://github.com/FuriLabs/network-manager/commit/46b81fe) |
| Andromeda | 2.0.3+git20261127210801, LXC 7.0.0-1 | [andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f) |
| Android image | andromeda-system-33, andromeda-vendor-33 16+git20250826010151, build 20-20250417, Android 13 | [andromeda-images-33@c5c70ce](https://github.com/FuriLabs/andromeda-images-33/commit/c5c70ce), based on [LineageOS 20](https://github.com/LineageOS/android/tree/lineage-20.0) |
| Composer | rebuilt from Waydroid's | [android_hardware_waydroid@03a4e99](https://github.com/waydroid/android_hardware_waydroid/commit/03a4e99) |

All of FuriLabs' repositories: [github.com/FuriLabs](https://github.com/FuriLabs).

## For maintainers, licence

Maintainers are welcome to use any of this under the licence of the project it belongs to. Every README names the repository, commit, file and cause.

The MIT licence in `LICENSE` covers only the scripts and texts of this project. The diffs and the prebuilt programs stay under the licence of the project they come from, for example GPL-3.0-or-later for phoc and phosh: [LICENSING.md](LICENSING.md).
