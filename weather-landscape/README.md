# weather-landscape

GNOME Weather can be scrolled in landscape, so the whole page can be reached.

**Works on:** FuriPhone FLX1s with FuriOS. Not tested on other devices.

**Problem:** in landscape, the page of GNOME Weather is higher than the screen, and the app has no area that scrolls up and down.

| | Without it | With it |
|---|---|---|
| Landscape, 200 % scale | The page needs 458 points, about 260 are free. The rest is cut off | The page scrolls up and down |
| Portrait | The page fits | Unchanged |

The patch replaces `/usr/share/org.gnome.Weather/org.gnome.Weather.data.gresource`, the layout of the app. GNOME has a report about the problem since June 2022: [Cannot scroll the main weather display view on a phone in landscape orientation](https://gitlab.gnome.org/GNOME/gnome-weather/-/work_items/243).

## Install

The [menu](../README.md#install) installs it as entry "Weather landscape". Without the menu:

```sh
cd weather-landscape
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

If Weather is open, close it and open it again. A restart of the phone is not needed.

## Undo

```sh
sh patch.sh undo
```

The original comes back. Close and open Weather afterwards. `sh patch.sh status` shows whether the patch is active.

## Limits

- An update of `gnome-weather` replaces the file, and the page is cut off again. Run `status`, then `install` again. `dpkg -V gnome-weather` reports the file as changed.
- The script stops at another version of the package. `--force` installs anyway, after a backup. The app may then not start.

## Tests

| Version | FLX1s | PC |
|---|---|---|
| 1.0 | 2026-12-29: the page scrolls in landscape | Layout and height in both directions, with stand-ins for the forecast |
| `patch.sh` | File put in place by hand | `install`, `undo`, refusal of another version (emulated) |

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `gnome-weather` 50.0-3, from Debian |
| Original `org.gnome.Weather.data.gresource` | sha256 `9f8eac6208787d11…` |
| Source | [GNOME/gnome-weather, 50.0](https://gitlab.gnome.org/GNOME/gnome-weather/-/tree/50.0) |

## Building the file

`glib-compile-resources` is in the package `libgio-2.0-dev-bin`. It needs `xmllint` from `libxml2-utils`.

```sh
git clone --branch 50.0 https://gitlab.gnome.org/GNOME/gnome-weather.git
cd gnome-weather
git apply ../FuriOS_Patches-main/weather-landscape/patches/scroll-area.patch
cd data
glib-compile-resources org.gnome.Weather.data.gresource.xml
```

Without the patch, this gives the file of the package, byte for byte. With it, every file inside is the same as in `prebuilt/`. The checksum differs, because the files are packed in another order.

## For maintainers

In `data/weather-widget.ui`, `outerBox` is a direct child of `Gjs_WeatherWidget`. Its minimum height becomes the minimum height of the window. [`scroll-area.patch`](patches/scroll-area.patch) puts a `GtkScrolledWindow` in between, with `hscrollbar-policy` never and `propagate-natural-height` true. The hourly and daily forecasts keep their horizontal scrolling. Not offered to GNOME yet.
