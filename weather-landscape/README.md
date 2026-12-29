# weather-landscape

GNOME Weather can be scrolled in landscape, so the whole page can be reached.

**Works on:** FuriPhone FLX1s with FuriOS. Not tested on other devices.

**The problem:** the page of GNOME Weather is higher than the screen in landscape. The lower part is cut off, and the app has no area that scrolls up and down.

| | Without it | With it |
|---|---|---|
| Landscape, 200 % scale | The page needs 458 points, about 260 are free below the title bar. The rest is cut off | The page scrolls up and down |
| Portrait | The page fits | Unchanged |

The height of the page was measured on a PC with the layout of the app and stand-ins for the forecast.

The patch replaces one file, `/usr/share/org.gnome.Weather/org.gnome.Weather.data.gresource`. It contains the layout of the app. The new one, `prebuilt/org.gnome.Weather.data.gresource`, has the same content plus this diff:

- [`patches/scroll-area.patch`](patches/scroll-area.patch): a vertical scroll area around the page

Lines with `-` are the original, lines with `+` are the patched version.

The same problem has been reported to GNOME: [Cannot scroll the main weather display view on a phone in landscape orientation](https://gitlab.gnome.org/GNOME/gnome-weather/-/work_items/243) (open since June 2022).

## Install

```sh
cd weather-landscape
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

If Weather is open, close it and open it again. A restart of the phone is not needed.

## Undo

```sh
sh patch.sh undo
```

This puts the saved original back. Then close and open Weather in the same way.

`sh patch.sh status` shows whether the patch is active.

## Environment

| | |
|---|---|
| Package | `gnome-weather` 50.0-3, from Debian |
| Original `org.gnome.Weather.data.gresource` | sha256 `9f8eac6208787d11…` |
| Source | [GNOME/gnome-weather, 50.0](https://gitlab.gnome.org/GNOME/gnome-weather/-/tree/50.0) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-29: the page scrolls in landscape. The file was put in place by hand.  
**On a PC:** the layout in landscape and portrait, with stand-ins for the forecast. `patch.sh` itself has run only on a PC (emulated FuriOS): `install`, `undo`, and another version of the package, which it refuses.

## Good to know

- An update of `gnome-weather` replaces the file, and the page is cut off again. Run `status` after an update, then `install` again. `dpkg -V gnome-weather` reports the file as changed.
- Another version of the package: the script stops. `--force` installs anyway, after a backup. The app may then not start; `undo` puts the original back.

## Building the file

`glib-compile-resources` is in the package `libgio-2.0-dev-bin`, and `xmllint`, which it needs, in `libxml2-utils`.

```sh
git clone --branch 50.0 https://gitlab.gnome.org/GNOME/gnome-weather.git
cd gnome-weather
git apply ../FuriOS_Patches-main/weather-landscape/patches/scroll-area.patch
cd data
glib-compile-resources org.gnome.Weather.data.gresource.xml
```

Without the patch, this gives the file of the package, byte for byte. With it, every file inside is the same as in `prebuilt/`; the checksum differs, because the files are packed in another order.

## For maintainers

[GNOME/gnome-weather, 50.0](https://gitlab.gnome.org/GNOME/gnome-weather/-/tree/50.0), `data/weather-widget.ui`: `outerBox` is a direct child of `Gjs_WeatherWidget`, so its minimum height becomes the minimum height of the window. The patch puts a `GtkScrolledWindow` in between, with `hscrollbar-policy` set to never and `propagate-natural-height` set to true. The hourly and daily forecasts keep their own horizontal scrolling. Not offered to GNOME yet.
