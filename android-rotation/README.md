# android-rotation

Android turns with the phone. It fills the screen in every direction, looks sharp, and takes touches in the right place.

**Works on:** Andromeda, the Android container of FuriOS, on the FLX1s. Not tested on Waydroid.

**Problem:** the composer, Android's display program, sets the size of its display at the start (826x1742 on a 720x1600 panel) and ignores later turns.

| | Without it | With it |
|---|---|---|
| Turn | Android is cut off or fills only a part of the screen | It has the size of the panel and turns its own picture |
| Sharpness | Slightly blurred | One pixel of Android is one pixel of the panel |
| Apps that only allow portrait, in landscape | A narrow strip | They fill the screen |

The patch adds five files in `/var/lib/andromeda/overlay/vendor`, the overlay folder of Andromeda. The Android image is not changed.

- `lib64/hw/hwcomposer.andromeda.so`: the composer
- `etc/init/furios-patches-rotation.rc` and `etc/furios-patches-rotation.sh`: turn Android's picture
- `etc/furios-patches-fill.sh` and `etc/furios-patches-fill.jar`: for apps that only allow portrait

[andromeda-composer-watchdog](../andromeda-composer-watchdog/) is needed too. Without it, FuriOS stops this composer after every start. [phoc-rotation-fixes](../phoc-rotation-fixes/) corrects the cards of the app switcher in landscape.

## Install

1. Switch Android off in Settings > Android: first "Auto start", then Android. The script stops if Android is on.
2. Install with the [menu](../README.md#install), entry "Android rotation", or without it:

   ```sh
   cd android-rotation
   sh patch.sh check      # does it fit? changes nothing
   sh patch.sh install    # needs the whole folder
   ```

3. Hold the phone upright and switch Android on. If all is well, switch on "Auto start" too.

## Undo

Switch Android off as above, then run:

```sh
sh patch.sh undo
```

Switch Android on again. It then uses the composer of the image. When it is up, give it back its own rotation settings:

```sh
sudo andromeda shell -- wm fixed-to-user-rotation default
sudo andromeda shell -- wm user-rotation lock 0
sudo andromeda shell -- wm user-rotation free
```

`sh patch.sh status` shows whether the patch is active.

## Limits

- Android covers the whole screen. A touch at the top edge shows the bars of the phone. A swipe from the bottom edge opens the app switcher; with phoc-rotation-fixes older than 1.3, it shows the bars first.
- Text is about 15 % larger than before. `andromeda app launch com.android.settings` opens Android's settings, where "Display size and text" changes it.
- The rotation of the phone decides. Android's own switch for auto-rotate has no effect. It is on, because apps read it.
- **Apps that only allow portrait** can look stretched in landscape or need more scrolling. Some keep small bars at the sides, because they refuse other sizes and set a longest shape. This command brings back the narrow strip for all of them, after Android was switched off and on:

  ```sh
  sudo andromeda shell -- setprop persist.furios_patches.fill false
  ```

- Apps that only allow landscape stay small in portrait.
- **Android is upside down in landscape** if FuriOS has changed phoc. This command corrects it, after Android was switched off and on:

  ```sh
  sudo andromeda shell -- setprop persist.andromeda.invert_buffer_transform false
  ```

- FuriOS updates do not remove the files, so this composer would hide a newer one. Switch Android off before an update, and run `sh patch.sh status` after it.
- The script stops at another Android image. `--force` installs anyway. Android may then not start; `undo` helps.

## Tests

| Version | FLX1s | Other |
|---|---|---|
| 1.2 | 2026-12-29: Android apps turn in both directions | Tablet with Waydroid, Android 13: apps see auto-rotate as on |
| 1.1 | 2026-12-29: apps that only allow portrait fill the width in landscape | The same tablet: they fill the display |
| 1.0 | 2026-12-24: four starts of Android, landscape in both directions, touch, keyboard, lock and unlock | PC (emulated): the composer with a stand-in for Android, without a graphics chip |
| `patch.sh` | `install` | PC (emulated): `install`, `undo` |

The tablet ran without this composer.

**Not tested:** Andromeda's original `images.py`. The test phone had other display size settings in it, which this composer does not read.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `andromeda` 2.0.3+git20261127210801.92a235f.forky.production |
| Android image | `andromeda-vendor-33` 16+git20250826010151.c5c70ce, build 20-20250417, `vendor.img` sha256 `e1872e1a271a3694…` |
| phoc | 0.58.0-1+furios1 (998aaee, source 0.44) |
| Source | [waydroid/android_hardware_waydroid@03a4e99](https://github.com/waydroid/android_hardware_waydroid/commit/03a4e996306ebbf394ad43a2d07d5a3a7b608719), LineageOS 20 |

## For maintainers

In `hwcomposer/wayland-hwc.cpp`, `xdg_surface_handle_configure` and `choose_width_height()` use only the first configure. The patches cancel the output transform with `wl_surface.set_buffer_transform` and report it in `andromeda.output_rotation`.

The composer is built from the source above plus eight diffs, in this order:

1. [`0001-furios-differences.patch`](patches/0001-furios-differences.patch): from Waydroid's composer to that of FuriOS, rebuilt, see [LICENSING.md](../LICENSING.md)
2. [`0002-binder-threadpool.patch`](patches/0002-binder-threadpool.patch): crash at the start
3. [`0003-rotation.patch`](patches/0003-rotation.patch): rotation, touch, full screen
4. [`0004-stale-layer-names.patch`](patches/0004-stale-layer-names.patch): no extra window during a turn
5. [`0005-sharp-picture.patch`](patches/0005-sharp-picture.patch): one pixel to one pixel
6. [`0006-turn-at-once.patch`](patches/0006-turn-at-once.patch): no flash during a turn
7. [`0007-switcher-picture.patch`](patches/0007-switcher-picture.patch): card in the app switcher
8. [`0008-first-window.patch`](patches/0008-first-window.patch): no black screen at the start

[`android-files.patch`](patches/android-files.patch) contains the three small files. [`fill/Fill.java`](fill/Fill.java) is the source of `prebuilt/furios-patches-fill.jar`.

Andromeda is a fork of Waydroid. The change could be ported if names and paths are adapted. `persist.andromeda.invert_buffer_transform` has to be false for phoc 0.50 or newer and for other compositors.
