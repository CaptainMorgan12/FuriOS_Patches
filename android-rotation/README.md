# android-rotation

Android turns with the phone: full screen, sharp, touch in the right place.

**Applies to:** Andromeda, the Android container of FuriOS, on the FLX1s. Not tested on Waydroid. Andromeda is a Waydroid fork; the source change could be ported if the names and paths are adapted, and `persist.andromeda.invert_buffer_transform` is false for phoc 0.50 or newer or another compositor.

**Problem:** when the phone is turned, Android keeps its old size: it is cut off or fills only a part of the screen. Its picture is slightly blurred.

**Cause:** Android's composer fixes the size of its display at the start (826x1742 on a 720x1600 panel) and ignores later turns of the screen.

**Change:** three new files in Andromeda's overlay folder `/var/lib/andromeda/overlay/vendor`: the composer library `lib64/hw/hwcomposer.andromeda.so`, `etc/init/furios-patches-rotation.rc` and `etc/furios-patches-rotation.sh`. The Android image is not changed.

**Before:** one fixed size, chosen at the start.  
**After:** Android always has the size of the panel, turns its own picture with the phone, and every pixel is shown one to one.

- [`patches/android-files.patch`](patches/android-files.patch): the two small files, new
- [`patches/0001-furios-differences.patch`](patches/0001-furios-differences.patch): from Waydroid's composer to FuriOS' (rebuilt, see LICENSING.md)
- [`patches/0002-binder-threadpool.patch`](patches/0002-binder-threadpool.patch): crash at the start
- [`patches/0003-rotation.patch`](patches/0003-rotation.patch): rotation, touch, full screen
- [`patches/0004-stale-layer-names.patch`](patches/0004-stale-layer-names.patch): no extra window while turning
- [`patches/0005-sharp-picture.patch`](patches/0005-sharp-picture.patch): one to one
- [`patches/0006-turn-at-once.patch`](patches/0006-turn-at-once.patch): no flash while turning
- [`patches/0007-switcher-picture.patch`](patches/0007-switcher-picture.patch): app switcher
- [`patches/0008-first-window.patch`](patches/0008-first-window.patch): no black screen at the start

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd android-rotation
sh patch.sh check      # looks whether it fits, changes nothing
sh patch.sh install
```

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

Before: Settings > Android, switch "Auto start" off, then Android off. The script stops if Android is on. After: switch Android on, with the phone upright. If all is well, also "Auto start".

## Undo

```sh
sh patch.sh undo
```

Android must be off, as above. Then switch it on again; it uses the library of the image. When it is up, give it back its own rotation settings:

```sh
sudo andromeda shell -- wm fixed-to-user-rotation default
sudo andromeda shell -- wm user-rotation lock 0
sudo andromeda shell -- wm user-rotation free
```

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `andromeda` 2.0.3+git20261127210801.92a235f.forky.production |
| Android image | `andromeda-vendor-33` 16+git20250826010151.c5c70ce, build 20-20250417, `vendor.img` sha256 `e1872e1a271a3694…` |
| phoc | 0.58.0-1+furios1 (998aaee, source 0.44) |
| Source | [waydroid/android_hardware_waydroid@03a4e99](https://github.com/waydroid/android_hardware_waydroid/commit/03a4e996306ebbf394ad43a2d07d5a3a7b608719), LineageOS 20 |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: four starts of Android, landscape in both directions, touch, keyboard, lock and unlock.  
**On a PC:** `prebuilt/hwcomposer.andromeda.so` under emulation, with a stand-in for Android; no GPU. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## Notes

- Install andromeda-composer-watchdog too, otherwise FuriOS kills this composer at every start as well. For right app switcher pictures in landscape: phoc-rotation-fixes.
- Android covers the whole screen. Touch the top or bottom edge to get the phone's bars.
- Text is about 15 % larger than before. Change it in Android's settings: `andromeda app launch com.android.settings`, "Display size and text".
- The phone's rotation decides. Android's own rotation switch has no effect, and apps cannot turn the screen by themselves. Apps that only work upright get bars at the sides.
- App switcher: only the Android app in front is redrawn when the phone turns. Cards of other Android apps keep their last picture and can lie on their side until you open the app.
- Upside down in landscape means that FuriOS changed phoc: `sudo andromeda shell -- setprop persist.andromeda.invert_buffer_transform false`, then Android off and on.
- Updates do not remove the files, so this library would hide a newer one. Switch Android off before an update, run `sh patch.sh status` after it.
- The test phone also had a changed `images.py` (display size settings). This library does not read them; not tested with the original file.
- Another Android image: the script stops. `--force` installs anyway; Android may then not start, `undo` helps.

**For maintainers:** [waydroid/android_hardware_waydroid@03a4e99](https://github.com/waydroid/android_hardware_waydroid/commit/03a4e996306ebbf394ad43a2d07d5a3a7b608719), `hwcomposer/wayland-hwc.cpp`, `xdg_surface_handle_configure` and `choose_width_height()`: only the first configure is used. The patches cancel the output transform with `wl_surface.set_buffer_transform` and report it in `andromeda.output_rotation`.
