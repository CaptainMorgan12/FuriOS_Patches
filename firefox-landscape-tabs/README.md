# firefox-landscape-tabs

More height for websites when Firefox is used in landscape: the tabs move from the top to a list at the right. In portrait, two tabs and a bit of the next one are in sight instead of one.

**Works on:** FuriPhone FLX1s with FuriOS and Firefox 151. Not tested on other phones.

**The problem:** in landscape, the screen has 360 points of height at 200 % scale. The row of tabs, the address bar and the bars of the phone leave 224 of them for the website. In portrait, one tab takes the whole row, so the others are out of sight.

| | Without it | With it |
|---|---|---|
| Landscape, height of the website | 224 points | 269 points (+20 %) |
| Landscape, tabs | A row at the top, 8 in sight | A list at the right with icon and title, 6 in sight, the rest by scrolling |
| Portrait, tabs in sight | 1 | About 2.2. A single tab keeps the whole row |

![Left: Firefox on FuriOS, a row of tabs at the top in landscape and one tab in sight in portrait. Right: a list at the right in landscape and two tabs and a bit in portrait](../media/firefox-tabs.png)

*Firefox 151.0.4 on a PC in the size of the phone's screen, with local test pages. The address bar is striped because a test program controls Firefox.*

**What changes**

- Landscape: + (new tab) and the settings stand side by side above the list. The open tab has a close button. A tab with sound has a mark on its icon. Everything else is in the menu of a tab, held with the finger.
- Portrait: each tab takes 1/2.2 of the row. + stays at the right.
- Firefox changes by itself when the phone is turned. Order, open tab, pinned tabs and groups stay.
- Nothing else in Firefox is changed. The colours follow the theme of Firefox.

**Tip:** for a dark list, open the menu of Firefox, "Add-ons and themes", "Themes", and enable "Dark".

## Install

With the [menu](../README.md#install), entry "Firefox tabs", or only this one:

```sh
cd firefox-landscape-tabs
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

If Firefox is open, close it and open it again. A restart of the phone is not needed.

**For the tabs in portrait:** open `about:mobile` in Firefox. "Show focused tab only" has to be on, as it is in FuriOS from the start. If it is off, FuriLabs' own small tabs are shown and nothing is changed in portrait.

## Size of the list

Open `about:config` in Firefox, search for `landscape-tabs.size` and enter one of these letters. It takes effect at once.

| Size | Icon | Width of the list | Height of a row | Content |
|---|---|---|---|---|
| a | 20 | 44 | 29 | Icon |
| b | 24 | 48 | 33 | Icon |
| c | 24 | 56 | 37 | Icon |
| d | 20 | 68 | 37 | Icon and three letters |
| **e** | 20 | 131 | 37 | Icon and title, about 14 letters, 10 on the open tab. Preset |

All values in points; at 200 % scale, one point is two pixels. The website is 269 points high with every size.

## Undo

```sh
sh patch.sh undo
```

This removes the four files. Then close and open Firefox. A size set in `about:config` stays in the profile and has no effect any more.

`sh patch.sh status` shows whether the patch is active.

**By hand:** delete `landscape-tabs-prefs.js` first. Firefox does not start if this file names a script that is missing.

## Good to know

- **The configuration of FuriLabs keeps working.** The package `mobile-config-firefox-furios` adapts Firefox to the phone. Firefox reads only one start script, so the one of this patch runs FuriLabs' first. Its files are not changed.
- The four files belong to no package, so an update of Firefox should leave them in place. This was not tried. If a new version of Firefox has other names for its parts, the list looks like Firefox' own or parts of it do; `undo` helps then.
- The setting "Vertical tabs" of Firefox is controlled by the patch. A choice made by hand is reset at the next start.
- The list appears only if the window is wider than high and at most 500 points high. On a larger screen nothing changes.

## Environment

| | |
|---|---|
| Package | `firefox` 151.0.4-1; the script also installs with other versions |
| FuriLabs' configuration | [mobile-config-firefox-furios@4ff3089](https://github.com/FuriLabs/mobile-config-firefox-furios/commit/4ff3089) |
| New files | `landscape-tabs.js`, `.css` and `.manifest` in `/usr/lib/firefox`, `landscape-tabs-prefs.js` in `/usr/lib/firefox/defaults/pref` |

**On the phone:** FLX1s, FuriOS 14 forky, Firefox 151.0.4-1, 2026-12-30: the list in landscape with icon and title (size e) and the tabs in portrait look right; before that, sizes b and c. The files were put in place by hand.  
**On a PC:** Firefox 151.0.4 without a visible window, with FuriLabs' configuration. Ten turns each way with 20 tabs: order, open tab, a pinned tab, a group and the sound mark were kept; a change took 17 to 32 ms. With the final script five turns. Size e ran once, in landscape with 8 tabs and a light theme. Firefox 162 was tested with an earlier state of the files, ten turns. `patch.sh` has run only on a PC (emulated FuriOS with a stand-in for Firefox).

**Not tested:** Firefox without FuriLabs' configuration, size e with pinned tabs, groups or a private window, an update of Firefox.

## For maintainers

Firefox has one setting for the direction of the tabs, `sidebar.verticalTabs`, for landscape and portrait alike. `files/landscape-tabs.js` is an autoconfig file: it switches this setting when `(orientation: landscape) and (max-height: 500px)` changes, an event and no timer. It writes only default values (`sidebar.verticalTabs`, `sidebar.position_start`, `sidebar.animation.enabled`, `sidebar.revamp.round-content-area`, `sidebar.verticalTabs.dragToPinPromo.dismissed`), nothing in the profile except that a user value of `sidebar.verticalTabs` is cleared. `files/landscape-tabs.css` is registered as a user style sheet; it is loaded through a `chrome:` address, because newer versions of Firefox refuse `file:` there.

A style sheet alone is not enough: with horizontal tabs drawn as a column, the tab row takes every movement of the finger and scrolls sideways (`on_touchmove` in `arrowscrollbox.js`, 151 and 162).

Not offered to mobile-config-firefox.
