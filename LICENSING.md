# Licences

`LICENSE` (MIT) covers what was written for this project:

- the `patch.sh` scripts, `patches.sh` and the texts
- the two files of wifi-first-with-vpn and the four files of firefox-landscape-tabs
- `android-rotation/fill/Fill.java` with `prebuilt/furios-patches-fill.jar`
- lean-wallpapers, which contains no pictures
- the recordings in `media/`

The recordings show the interface of phosh, with apps drawn for this project. `media/firefox-tabs.png` shows Firefox (MPL-2.0) with test pages made for this project. The pictures of the keyboard (`media/keyboard*.png`, `media/cursor-above-keyboard.png`, `media/tall-window.webp`) were drawn with Stevia (GPL-3.0-or-later). The app in them is a stand-in made for this project.

`LICENSE` does **not** cover the diffs in `patches/` and the programs in `prebuilt/`. They stay under the licence of the project they come from. The texts are in [LICENSES](LICENSES/).

| Folder | Comes from | Licence |
|---|---|---|
| phoc-rotation-fixes | [FuriLabs/phoc](https://github.com/FuriLabs/phoc) | GPL-3.0-or-later; `layer-shell.c` also MIT |
| phosh-rotation-fixes, phosh-switcher-cards, phosh-home-bar-landscape | [FuriLabs/phosh](https://github.com/FuriLabs/phosh) | GPL-3.0-or-later |
| keyboard-lower-split | [World/Phosh/stevia](https://gitlab.gnome.org/World/Phosh/stevia) | GPL-3.0-or-later |
| ofono2mm-signal-icon, ofono2mm-band-71 | [FuriLabs/ofono2mm](https://github.com/FuriLabs/ofono2mm) | GPL-2.0 (`LICENSE` there); its `debian/copyright` lists `main.py` and `mm_modem.py` as BSD-3-Clause |
| andromeda-composer-watchdog, android-autostart-wait-for-keyboard | [FuriLabs/andromeda](https://github.com/FuriLabs/andromeda) | GPL-3.0-or-later |
| signal-strength-scale, wifi-dhcp-broadcast | [FuriLabs/adaptation-furiphone-radon](https://github.com/FuriLabs/adaptation-furiphone-radon) | BSD-3-Clause |
| android-rotation | [waydroid/android_hardware_waydroid](https://github.com/waydroid/android_hardware_waydroid) | per file Apache-2.0 or MIT; the repository has no licence file |
| weather-landscape | [GNOME/gnome-weather](https://gitlab.gnome.org/GNOME/gnome-weather) | GPL-2.0-or-later |

## Source of the prebuilt programs

| File | Licence | Source |
|---|---|---|
| `phoc-rotation-fixes/prebuilt/phoc` | GPL-3.0-or-later, contains gmobile (LGPL-2.1-or-later) | [FuriLabs/phoc, commit 998aaeeb5db3eb74f040beb1523202780e8eb150](https://github.com/FuriLabs/phoc/tree/998aaeeb5db3eb74f040beb1523202780e8eb150) plus `phoc-rotation-fixes/patches/*.patch` |
| `phosh-rotation-fixes/prebuilt/phosh` | GPL-3.0-or-later, contains libcall-ui (LGPL-2.1-or-later) and libgnome-volume-control (GPL-2.0-or-later) | [FuriLabs/phosh, commit bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c](https://github.com/FuriLabs/phosh/tree/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) plus `phosh-rotation-fixes/patches/*.patch` |
| `phosh-switcher-cards/prebuilt/phosh` | as above | the same commit plus `phosh-switcher-cards/patches/*.patch` |
| `phosh-home-bar-landscape/prebuilt/phosh` | as above | the same commit plus `phosh-home-bar-landscape/patches/*.patch` |
| `keyboard-lower-split/prebuilt/phosh-osk-stevia` | GPL-3.0-or-later | [World/Phosh/stevia, tag v0.57.0](https://gitlab.gnome.org/World/Phosh/stevia/-/tree/v0.57.0) with the `debian/` folder of Debian's package 0.57.0-2, plus `keyboard-lower-split/patches/*.patch` |
| `android-rotation/prebuilt/hwcomposer.andromeda.so` | Apache-2.0, MIT and similar, notices in `android-rotation/prebuilt/NOTICE` | [waydroid/android_hardware_waydroid, commit 03a4e996306ebbf394ad43a2d07d5a3a7b608719](https://github.com/waydroid/android_hardware_waydroid/tree/03a4e996306ebbf394ad43a2d07d5a3a7b608719) plus `android-rotation/patches/0*.patch` |
| `weather-landscape/prebuilt/org.gnome.Weather.data.gresource` | GPL-2.0-or-later | [GNOME/gnome-weather, tag 50.0](https://gitlab.gnome.org/GNOME/gnome-weather/-/tree/50.0) plus `weather-landscape/patches/scroll-area.patch` |

firefox-landscape-tabs contains no code of Firefox or of [mobile-config-firefox-furios](https://github.com/FuriLabs/mobile-config-firefox-furios) (MPL-2.0). Its script runs the start script of that package, which stays where it is, unchanged. The rule for the tabs in portrait uses the names of Firefox' own style variables and one measure of that package, 71 points for the buttons in the row of tabs.

phoc and phosh were built with the `debian/` folder of these commits. The GPL obliges whoever passes the programs on to keep that source available, also if FuriLabs should remove it.

## Open question: the rebuilt composer

- FuriOS' own composer, `hwcomposer.andromeda.so`, is a changed version of Waydroid's. FuriLabs has not published its source, and its licences do not require that.
- The one here was built from Waydroid's public source. To behave like FuriOS' version, details such as names, default values and conditions were taken from the shipped file by reading its strings and instructions. They are in `0001-furios-differences.patch`.
- FuriOS' file itself, or parts of it, are not included. FuriLabs was not asked.

This is a description, not legal advice.
