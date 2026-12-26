# FuriOS_Patches

Nine fixes for the FuriPhone FLX1s with FuriOS: Android that turns with the phone, a calm and correct Phosh when the screen turns, mobile signal, WiFi. Every patch is a folder with a script, its files and the diff, and can be undone.

**Unofficial, no guarantee, at your own risk.** Not made or checked by FuriLabs. Tested on one FLX1s with the versions below. If your versions match or are close, the patches will likely work, without guarantee.

| Patch | Rev. | What it fixes | Applies to | Activate with |
|---|---|---|---|---|
| [android-rotation](android-rotation/) | 1.0 | Android turns with the phone, full screen and sharp | Andromeda on FLX1s, not Waydroid: own library, property and HIDL names | Android off before, on after |
| [andromeda-composer-watchdog](andromeda-composer-watchdog/) | 1.0 | FuriOS kills Android's composer at every start | Andromeda, not Waydroid: the service exists only there | restart of the phone |
| [android-autostart-wait-for-keyboard](android-autostart-wait-for-keyboard/) | 1.0 | shell crash while typing the password after a start | Andromeda, not Waydroid: own autostart service | nothing, works from the next start |
| [phoc-rotation-fixes](phoc-rotation-fixes/) | 1.1 | app switcher pictures in landscape, flashing panels, black areas while the screen turns | FuriLabs' phoc on FLX1s | restart of the phone, or of the shell |
| [phosh-rotation-fixes](phosh-rotation-fixes/) | 1.0 | rotation lock, stuck direction, half-turned cards | FuriLabs' phosh on FLX1s | restart of the phone, or of the shell |
| [ofono2mm-signal-icon](ofono2mm-signal-icon/) | 1.0 | no signal and no "4G" after a start | FuriLabs' ofono2mm | restart of the phone |
| [ofono2mm-band-71](ofono2mm-band-71/) | 1.0 | LTE band 71 | FuriLabs' ofono2mm, modem with band 71 | restart of the phone, then `enable` |
| [signal-strength-scale](signal-strength-scale/) | 1.0 | too few signal bars for LTE | MediaTek radio configuration of the FLX1s | restart of the phone |
| [wifi-dhcp-broadcast](wifi-dhcp-broadcast/) | 1.0 | WiFi gets no address | WiFi driver of the FLX1s | restart of the phone |


## Install

On the phone, in the terminal:

```sh
wget https://github.com/CaptainMorgan12/FuriOS_Patches/archive/refs/heads/main.zip
unzip main.zip
cd FuriOS_Patches-main/wifi-dhcp-broadcast     # the patch you want
sh patch.sh check
sh patch.sh install
```

Or download it with the browser ("Code", "Download ZIP"). With git: `git clone https://github.com/CaptainMorgan12/FuriOS_Patches.git` (needs a git that supports SHA-256 repositories). A single patch folder also works alone.

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

- The script checks versions and checksums, saves the original files in `/var/lib/furios-patches`, then changes them. It asks for your password.
- It offers the restart at the end, the default is No. **Several patches need only one restart, after the last one.** `--no-prompt` never asks.
- Changed text files of another version: it tries the diff and installs only if every line fits. Packaged programs on another version: it stops; `--force` installs anyway, after a backup.
- A newer revision of a patch installs over an older one, without an undo first; the saved FuriOS originals stay. `status` says which revision is installed. Changes: [CHANGELOG.md](CHANGELOG.md).

## Which patches belong together

- android-rotation: install andromeda-composer-watchdog too, otherwise FuriOS kills this composer as well. It is best with phoc-rotation-fixes (pictures in landscape) and phosh-rotation-fixes (cards correct themselves).
- android-rotation is made for a phoc older than 0.50. FuriOS' phoc is 0.44 inside, although the package says 0.58. If an update changes that, Android is upside down in landscape: set `persist.andromeda.invert_buffer_transform` to false, see its README.
- The two ofono2mm patches work alone or together, in any order. All others are independent.

## Tested with

| Component | Version | Physical FLX1s | On a PC |
|---|---|---|---|
| FuriOS | forky, VERSION 14.0, kernel 4.19.325-furiphone-radon | yes | packages and files only, emulated |
| phoc | 0.58.0-1+furios1 (998aaee) | yes | our program emulated, and the same source built for the PC |
| phosh | 0.58.0-1+furios0 (bf5f21f) | yes | our program emulated |
| phosh, phoc | 0.59, with and without those of our source patches that fit | no | native, phoc and phosh built from Debian's source |
| Composer | Android image 20-20250417 | yes | our library emulated, stand-in for Android |
| Andromeda | 2.0.3 (92a235f) | yes | files only, Android not running |
| ofono2mm | 1.9.1 (82d43ea) | yes | native, stand-in for oFono |
| `patch.sh` | all nine patches | **no** | emulated FuriOS |

Emulated: FuriOS' arm64 packages and programs run by qemu on a PC, without FuriOS' kernel, start, screen, GPU and modem. Native: run directly on the PC. On the phone the same files, some under another name, were put in place by hand; the `patch.sh` scripts have not run on a phone yet.

## Undo and updates

`sh patch.sh undo` puts the original files back, `sh patch.sh status` shows the present state.

A FuriOS update replaces patched files with its own; nothing breaks, the fault is back. Run `status` after an update, then `install` or `undo`. A new `install` then takes the new FuriOS file as the original, after the usual check. Exceptions: the files of android-rotation, android-autostart-wait-for-keyboard and wifi-dhcp-broadcast stay, and for signal-strength-scale the update keeps your version or asks. For android-rotation switch Android off before an update and run `status` after it.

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
| oFono | 1.29+git8-12+git20260928214003 | [ofono@45d1d49](https://github.com/FuriLabs/ofono/commit/45d1d49) |
| oFono binder plugin | 1.1.28-2+git20261111201117 | [ofono-binder-plugin@d89ff56](https://github.com/FuriLabs/ofono-binder-plugin/commit/d89ff56) |
| NetworkManager | 1.58.1-1+furios0+git20261002002226 | [network-manager@46b81fe](https://github.com/FuriLabs/network-manager/commit/46b81fe) |
| Andromeda | 2.0.3+git20261127210801, LXC 7.0.0-1 | [andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f) |
| Android image | andromeda-system-33, andromeda-vendor-33 16+git20250826010151, build 20-20250417, Android 13 | [andromeda-images-33@c5c70ce](https://github.com/FuriLabs/andromeda-images-33/commit/c5c70ce), based on [LineageOS 20](https://github.com/LineageOS/android/tree/lineage-20.0) |
| Composer | rebuilt from Waydroid's | [android_hardware_waydroid@03a4e99](https://github.com/waydroid/android_hardware_waydroid/commit/03a4e99) |

All of FuriLabs' repositories: [github.com/FuriLabs](https://github.com/FuriLabs).

## For maintainers, licence

Maintainers are welcome to take any of it under the licence of the project it belongs to; every README names repository, commit, file and cause.

The MIT licence in `LICENSE` covers only the scripts and texts of this project. The diffs and the prebuilt programs stay under the licence of the project they come from, for example GPL-3.0-or-later for phoc and phosh: [LICENSING.md](LICENSING.md).
