# FuriOS_Patches

Fixes for the FuriPhone FLX1s with FuriOS. With them, Android apps rotate together with the phone, the screen turns without glitches, the keyboard leaves more room for the text, and mobile signal and Wi-Fi work reliably. In landscape, Firefox shows more of the website.

![The app switcher while the phone is turned to landscape and back, before and after the patches, 10 times slower](media/rotation.webp)

*The phone is turned with the app switcher open, 10 times slower. Left: FuriOS as it comes. Right: with [android-rotation](android-rotation/), [phoc-rotation-fixes](phoc-rotation-fixes/) and [phosh-switcher-cards](phosh-switcher-cards/). Watch as video: [before](media/rotation-before.mp4), [after](media/rotation-after.mp4).*

<details>
<summary>Four moments as a picture</summary>

![Before: black areas, narrow Android apps and a panel that sweeps over the screen. After: none of these](media/rotation.png)

</details>

The recording was made on a PC that emulates FuriOS, with the same programs as on the phone. Android is replaced by a stand-in, and the phone's body and the apps are drawn. A real phone turns faster, and its timing can differ.

![The on-screen keyboard in landscape. Left: FuriOS, the keyboard hides the text field. Right: lower and split, the text field is visible](media/keyboard-landscape.png)

*The on-screen keyboard in landscape. Left: FuriOS as it comes. Right: with [keyboard-lower-split](keyboard-lower-split/). All layouts, also in portrait: [pictures](keyboard-lower-split/README.md#all-layouts). Since 1.2, the suggestions stand in two columns. Drawn on a PC with the same keyboard program.*

Ten patches and two options, shown, installed and removed by a menu: [Install](#install).

**Unofficial, without any warranty.** FuriLabs has neither made nor checked these patches. They were tested on one FLX1s with the versions listed below. On other versions they may work too, but there is no guarantee.

**How they were made:** developed with the help of an AI (large language model), following requirements and decisions made by a person, who also tested the results on a real FLX1s. Automated tests ran on a PC that emulates FuriOS.

## Problems and the patch for each

The numbers are the same as in the menu. A patch with two folders is installed and removed as one.

| No. | Patch | Without it | With it | Restart |
|---|---|---|---|---|
| 1 | **Screen rotation** ([phoc-rotation-fixes](phoc-rotation-fixes/) 1.4) | Panels flash and parts of the screen turn black while it rotates. Android apps flash on one side of the screen, and the phone's bars stay over them. With number 3, an Android app chosen in the app switcher after a turn lies on its side for a moment | The last picture stays until everything is redrawn. The bars are gone when the home bar is let go. Android apps come to the front upright | Phone or shell |
| 2 | **App switcher** ([phosh-switcher-cards](phosh-switcher-cards/) 1.5) | The screen gets stuck in the wrong direction and the rotation lock is lost. With number 3, Android apps in the app switcher are stretched or lie on their side | All three fixed. Apps in the switcher are upright at once and fill their card. The on-screen keyboard no longer opens behind Android apps | Phone or shell |
| 3 | **Android rotation** ([android-rotation](android-rotation/) 1.2 and [andromeda-composer-watchdog](andromeda-composer-watchdog/) 1.0) | Android apps are cut off or fill only part of the screen when the phone is turned. Android sometimes has no internet or restarts in part, because FuriOS stops its display program after every start | Android apps fill the screen in every direction and look sharp, also apps that only allow portrait. The display program keeps running | Phone. Android has to be off during the installation |
| 4 | **Android autostart** ([android-autostart-wait-for-keyboard](android-autostart-wait-for-keyboard/) 1.0) | The phone's interface can crash while the password is typed after a restart | Android waits until the typing is finished | None |
| 5 | **Split keyboard** ([keyboard-lower-split](keyboard-lower-split/) 1.3) | In landscape, the keyboard covers more than half of the screen and hides the text field. When it closes, the background is visible for a moment | It is lower, and split in two halves in landscape, the number pad too. The text field stays visible, and no background is seen when it closes. All keys for the terminal are in sight. An open keyboard stays open when the phone is turned | None |
| 6 | **Mobile signal** ([ofono2mm-signal-icon](ofono2mm-signal-icon/) 1.0 and [signal-strength-scale](signal-strength-scale/) 1.0) | The signal and "4G" icons are sometimes missing after a restart. One bar although LTE works well | The icons always appear, and the bars match the real signal | Phone |
| 7 | **Wi-Fi** ([wifi-dhcp-broadcast](wifi-dhcp-broadcast/) 1.0 and [wifi-first-with-vpn](wifi-first-with-vpn/) 1.0) | Wi-Fi accepts the password but only connects after many tries. With a VPN on, mobile data is used although Wi-Fi is connected | It connects at the first try and is used before mobile data | Phone |
| 8 | **Small wallpapers** ([lean-wallpapers](lean-wallpapers/) 1.0) | GNOME's wallpapers have 4096 x 4096 pixels and take up to 256 MB of memory | The same pictures in the size of the screen, about 10 MB | None |
| 9 | **Weather landscape** ([weather-landscape](weather-landscape/) 1.0) | In landscape, the lower part of GNOME Weather is cut off and cannot be reached | The page scrolls up and down | None |
| 10 | **Firefox tabs** ([firefox-landscape-tabs](firefox-landscape-tabs/) 1.0) | In landscape, the row of tabs takes height from the website. In portrait, only one tab is in sight | Landscape: a list at the right, 269 instead of 224 points for the website. Portrait: two tabs and a bit | Firefox |

**Options, only for some phones:**

| No. | Option | Without it | With it | Restart |
|---|---|---|---|---|
| 2b | **Higher home bar** ([phosh-home-bar-landscape](phosh-home-bar-landscape/) 1.4) | On some phones, holding the home bar in landscape does not open the keyboard | The bar is a little higher in landscape and easier to hold, the app switcher shows more. Contains number 2 | Phone or shell |
| 6b | **Band 71** ([ofono2mm-band-71](ofono2mm-band-71/) 1.0) | LTE band 71 (North America) is never used | It can be switched on | Phone, then `enable` |

All of them are made for the FLX1s, except lean-wallpapers: it works on any Debian-based phone with GNOME or Phosh. Numbers 3 and 4 need Andromeda, the Android of FuriOS; they do not work with plain Waydroid.

## Install

**For most people:** switch Android off, run these three lines in the terminal of the phone, enter `a` in the menu, and restart the phone at the end. Then switch Android on again.

```sh
wget -O main.zip https://github.com/CaptainMorgan12/FuriOS_Patches/archive/refs/heads/main.zip
unzip -qo main.zip
sh FuriOS_Patches-main/patches.sh
```

**Unpacking installs nothing.** The last line starts the menu.

**Android off:** Settings > Android, switch off "Auto start", then Android. If Android is still on, only one half of number 3 is installed, and the menu says what is waiting. Then switch Android off and enter `3`. When Android is switched on again, the phone has to be held upright.

The menu shows every patch with its state:

| State | Meaning |
|---|---|
| `ok` | Installed and up to date |
| `reboot` | Installed, active after a restart |
| `update` | Older version, damaged, put in place by hand, or replaced by a FuriOS update |
| `new` | Not installed |
| `1 of 2` | One of its two folders is installed. The missing one is named below the table |
| `option` | Optional, only for some phones: see its README |
| `!` | Not possible now. The reason is below the table |

| Input | What happens |
|---|---|
| `a` | Installs what is missing, except the options, and updates the rest. What is up to date stays as it is |
| `u` | Updates only what is already installed |
| `3` or `3 5` | Installs or updates only these, with all their folders |
| `2b` or `6b` | Installs this option |
| `r 3` | Removes number 3, the original files come back. An option of that number goes too |
| `r 2b` | Removes only the option |
| `c` | Checks again |
| `q` | Quits. If needed, it asks once whether to restart |

`u` is shown if something can be updated, `a` if something is missing. If neither is shown, the menu says that all is up to date.

The higher home bar (2b) contains number 2 and takes its place. While it is installed, `a`, `u` and `2` keep it up to date; `r 2b` goes back to the normal bar.

To update later, run the same three lines again and enter `u`. `a` also adds patches that are new.

**Without the menu:** the commands take the names of the folders.

```sh
sh FuriOS_Patches-main/patches.sh status                         # shows the state, changes nothing
sh FuriOS_Patches-main/patches.sh install --all                  # like "a"
sh FuriOS_Patches-main/patches.sh install wifi-dhcp-broadcast    # only this folder
sh FuriOS_Patches-main/patches.sh undo wifi-dhcp-broadcast
```

Every folder also has its own `patch.sh` with `check`, `install`, `status` and `undo`; the README there describes it. The ZIP file can be downloaded with the browser too ("Code", then "Download ZIP"), or with git: `git clone https://github.com/CaptainMorgan12/FuriOS_Patches.git` (needs a git version that supports SHA-256 repositories).

What the scripts do:

- They check whether the version on the phone fits. If not, they stop and change nothing.
- They save the original files in `/var/lib/furios-patches` before they change them.
- They ask for the password. What has changed in newer versions is in [CHANGELOG.md](CHANGELOG.md).

Keep the folders complete. The scripts need the files next to them.

For experts: if the version on the phone differs, text files are still patched as long as every line fits. For complete programs, `--force` installs anyway, after a backup. `--no-prompt` skips the question about the restart.

## Good to know

- **Android rotation needs both of its folders.** Without andromeda-composer-watchdog, FuriOS stops this display program as well. The menu installs both. It looks best together with numbers 1 and 2.
- **App switcher and higher home bar replace the same file.** One of the two is installed at a time, and one can be installed over the other.
- **phosh-rotation-fixes is no longer in the list.** Number 2 contains it. Where it is installed, the menu shows `update` and replaces it; [its folder](phosh-rotation-fixes/) stays.
- **The cards in the app switcher show which app is open, not what is in it right now.** With number 2, their pictures are from an earlier moment. A tap on a card opens the app with its current content.
- **Android is upside down in landscape after a FuriOS update?** Then the new version turns the picture itself. Set `persist.andromeda.invert_buffer_transform` to false; the README of android-rotation explains how.
- **keyboard-lower-split needs phoc-rotation-fixes 1.2 or newer**, if that patch is installed. With 1.1 the screen can stay in landscape while the keyboard is open.
- **Firefox tabs keeps the configuration of FuriLabs.** For the tabs in portrait, "Show focused tab only" has to be on in `about:mobile`; it is on in FuriOS from the start.
- All other patches are independent of each other.

## Undo and FuriOS updates

`r` in the menu, or `sh patch.sh undo` in the folder of a patch, puts the original files back.

A FuriOS update can replace a patched file with its own. Nothing breaks, but the old fault returns. After an update, start the menu and enter `u`.

Exceptions: android-rotation, android-autostart-wait-for-keyboard, wifi-dhcp-broadcast, wifi-first-with-vpn and lean-wallpapers survive updates. The files of firefox-landscape-tabs belong to no package and should stay too; this was not tried. For signal-strength-scale, the update keeps the patched version or asks. With android-rotation, switch Android off before a FuriOS update.

## What was tested

| Component | Version | On a real FLX1s | On a PC |
|---|---|---|---|
| FuriOS | forky, VERSION 14.0, kernel 4.19.325-furiphone-radon | Yes | Packages and files only, emulated |
| phoc | 0.58.0-1+furios1 (998aaee) | Yes | Emulated, and built for the PC from the same source |
| phosh | 0.58.0-1+furios0 (bf5f21f) | Yes | Emulated |
| phosh and phoc | 0.59, with and without the source patches that fit | No | Yes, built from Debian's source |
| Android's display program (composer) | Android image 20-20250417 | Yes | Emulated, without a real Android |
| Andromeda | 2.0.3 (92a235f) | Yes | Files only, Android not running |
| ofono2mm | 1.9.1 (82d43ea) | Yes | Yes, without a real modem |
| Keyboard (phosh-osk-stevia) | 0.57.0-2 | Yes, with 1.0 and 1.1 of keyboard-lower-split. 1.2: the terminal keys and word suggestions in landscape, the layout after a turn. 1.3: an open keyboard stays open in the terminal when the phone is turned | Emulated |
| gnome-backgrounds | 51 | Yes | Yes, including two updates |
| GNOME Weather | 50.0-3 | Yes | The layout, with stand-ins for the forecast |
| Firefox | 151.0.4-1 | Yes | Yes, without a visible window |
| phosh-switcher-cards | 1.5 | Only as part of phosh-home-bar-landscape 1.4, which contains the same code | Emulated |
| Android's settings for rotation | Android 13 | Yes with 1.1 of android-rotation: apps that only allow portrait fill the width. Android apps turn in both directions with 1.2 | On a tablet with Waydroid: apps see auto-rotate as on |
| The scripts (`patch.sh`) | all | **`install` of all except phosh-switcher-cards, phosh-rotation-fixes, weather-landscape and firefox-landscape-tabs**, in earlier versions. `undo` of none | Yes, in an emulated FuriOS; lean-wallpapers with Debian's package |
| The menu (`patches.sh`) | 2.1 | 2.0: the table, with everything installed before; 1.2: installing (`a` and by number) | Yes, in an emulated FuriOS. 2.1: update from the version before with `u`, removal, ten entries on a narrow screen. 2.0: nothing installed, everything installed by the version before, one of two folders installed, Android on, an older version, a damaged file, removal of every number. Not there: the state `reboot` and the question about the restart |

On that phone most files were already in place by hand, so the scripts mainly took them over.

"Emulated" means that the programs of FuriOS ran on a PC, but without the phone's kernel, screen, graphics chip and modem.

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
