# firefox-landscape-tabs

Websites get 20 % more height in landscape, because the tabs of Firefox move from the top to a list at the right. In portrait, two tabs and a part of the next one are in sight instead of one.

**Works on:** FuriPhone FLX1s with FuriOS and Firefox 151. Not tested on other phones.

**Problem:** in landscape, the screen has 360 points of height at 200 % scale. The tabs, the address bar and the bars of the phone leave 224 of them for the website. In portrait, one tab takes the whole row.

| | Without it | With it |
|---|---|---|
| Landscape, height of the website | 224 points | 269 points |
| Landscape, tabs | A row at the top, 8 in sight | A list at the right with icon and title, 6 in sight |
| Portrait, tabs in sight | 1 | About 2.2. A single tab keeps the whole row |

![Left: Firefox on FuriOS, a row of tabs at the top in landscape and one tab in sight in portrait. Right: a list at the right in landscape and two tabs and a part of the next one in portrait](../media/firefox-tabs.png)

*Firefox 151.0.4 on a PC in the size of the phone's screen, with local test pages. The address bar is striped because a test program controls Firefox.*

- New tab (+) and settings stand above the list. The open tab has a close button, and a tab with sound has a mark. Everything else is in the menu of a held tab.
- Firefox changes by itself when the phone is turned. Order, open tab, pinned tabs and groups stay.
- The colours follow the theme of Firefox. For a dark list, enable "Dark" under "Add-ons and themes", "Themes".
- The tabs in portrait need "Show focused tab only" in `about:mobile`, which is on in FuriOS from the start. With it off, FuriLabs' own small tabs are shown.

## Size of the list

The setting `landscape-tabs.size` in `about:config` takes one of these letters and has effect at once. The website is 269 points high with every size.

| Size | Icon | Width of the list | Height of a row | Content |
|---|---|---|---|---|
| a | 20 | 44 | 29 | Icon |
| b | 24 | 48 | 33 | Icon |
| c | 24 | 56 | 37 | Icon |
| d | 20 | 68 | 37 | Icon and three letters |
| **e** (preset) | 20 | 131 | 37 | Icon and title: about 14 letters, 10 on the open tab |

All values are in points. At 200 % scale, one point is two pixels.

## Install

The [menu](../README.md#install) installs it as entry "Firefox tabs". Without the menu:

```sh
cd firefox-landscape-tabs
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

If Firefox is open, close it and open it again. A restart of the phone is not needed.

## Undo

```sh
sh patch.sh undo
```

This removes the four files. Close and open Firefox afterwards. A size set in `about:config` stays in the profile without effect. `sh patch.sh status` shows whether the patch is active.

**By hand:** delete `landscape-tabs-prefs.js` first. Firefox does not start if this file names a script that is missing.

## Limits

- The patch controls the setting "Vertical tabs" of Firefox. A choice made by hand is reset at the next start.
- The list appears only if the window is wider than high and at most 500 points high.
- The files belong to no package, so an update of Firefox should leave them in place. If a new version uses other names for its parts, the list can look like Firefox' own. `undo` helps then.

## Tests

| Version | FLX1s | PC, Firefox without a visible window |
|---|---|---|
| 1.0, size e | 2026-12-30: list with icon and title, tabs in portrait | One run in landscape with 8 tabs and a light theme |
| 1.0, turn | - | Five turns: order, open tab, pinned tab, group and sound mark stay |
| Earlier states | 2026-12-30: sizes b and c | Ten turns with 20 tabs, Firefox 151 and 162. A change takes 17 to 32 ms with 151 |
| `patch.sh` | Files put in place by hand | `install`, `undo` in an emulated FuriOS with a stand-in for Firefox |

**Not tested:** Firefox without FuriLabs' configuration, an update of Firefox, and size e with pinned tabs, groups or a private window.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `firefox` 151.0.4-1. The script also installs with other versions |
| FuriLabs' configuration | [mobile-config-firefox-furios@4ff3089](https://github.com/FuriLabs/mobile-config-firefox-furios/commit/4ff3089) |
| New files | `landscape-tabs.js`, `.css` and `.manifest` in `/usr/lib/firefox`, `landscape-tabs-prefs.js` in `/usr/lib/firefox/defaults/pref` |

## For maintainers

- Firefox has one setting, `sidebar.verticalTabs`, for landscape and portrait. `files/landscape-tabs.js` switches it when `(orientation: landscape) and (max-height: 500px)` changes. This is an event, not a timer.
- `landscape-tabs.js` is an autoconfig file, and Firefox reads only one. It therefore runs the one of `mobile-config-firefox-furios` first. The files of that package are not changed.
- The script writes default values only: `sidebar.verticalTabs`, `sidebar.position_start`, `sidebar.animation.enabled`, `sidebar.revamp.round-content-area` and `sidebar.verticalTabs.dragToPinPromo.dismissed`. In the profile, it only clears a user value of `sidebar.verticalTabs`.
- `files/landscape-tabs.css` is a user style sheet. It is loaded through a `chrome:` address, because newer versions of Firefox refuse `file:` there.
- A style sheet alone is not enough. With horizontal tabs drawn as a column, the tab row takes every movement of the finger and scrolls sideways (`on_touchmove` in `arrowscrollbox.js`, 151 and 162).

Not offered to mobile-config-firefox.
