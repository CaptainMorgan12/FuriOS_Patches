# phoc-rotation-fixes

App switcher pictures the right way round, and no panels over the screen when it turns upright.

**Applies to:** Prebuilt file: FuriOS on FLX1s only. Not tested on Librem 5 or PinePhone; upstream phoc has the same panel code, so `panel-flash.patch` may help there after a rebuild.

**Problem:** in landscape the app switcher shows Android apps turned and squeezed. When the screen turns upright, the top panel and the app switcher sweep over it for a moment.

**Cause:** the thumbnail code overwrites the matrix that contains the surface's `buffer_transform`; the panel code starts a slide for folded panels that are at rest.

**Change:** `/usr/bin/phoc` is replaced by `prebuilt/phoc`, built from the same source plus these two diffs.

**Before:** Android cards are wrong in landscape, panels flash at every turn to upright.  
**After:** cards look like the app, folded panels stay hidden.

- [`patches/thumbnail.patch`](patches/thumbnail.patch): app switcher pictures
- [`patches/panel-flash.patch`](patches/panel-flash.patch): panels at rest

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd phoc-rotation-fixes
sh patch.sh check      # looks whether it fits, changes nothing
sh patch.sh install
```

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

Then restart the phone; the script offers it. Quicker is `sudo systemctl restart phosh.service`: it logs you out and closes all apps, the screen stays black for up to 15 seconds, and the first new session may end at once and start again by itself.

## Undo

```sh
sh patch.sh undo
```

Puts the saved original back, then the same restart.

If the screen stays black, the phone alone has no proven way back: it has no text console, and a restart starts the same file again. The script therefore checks first that the new program starts at all. Safety net, not tried on a phone: before restarting **only the shell**, run

```sh
sudo systemd-run --unit=phoc-undo --on-active=5min sh "$PWD/patch.sh" undo --no-prompt
```

If all is well: `sudo systemctl stop phoc-undo.timer`, otherwise the patch is undone after 5 minutes. If the screen is black: wait 5 minutes, then restart the phone with the power button.

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `phoc` 0.58.0-1+furios1+git20261008230537.998aaee.forky.production |
| Original `/usr/bin/phoc` | sha256 `c54ad4c8ec62549f…` |
| Source | [FuriLabs/phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaeeb5db3eb74f040beb1523202780e8eb150) (phoc 0.44 inside, although the package says 0.58) |
| wlroots | [FuriLabs/wlroots@9cdb7a0](https://github.com/FuriLabs/wlroots/commit/9cdb7a0) (0.17.4) |

Confirmed on: FuriPhone FLX1s, FuriOS 14 forky, 2026-12-24

## Notes

- A finger resting on the bottom bar while the phone turns still makes the panel slide once.
- `dpkg -V phoc` reports the file as changed. An update of `phoc` replaces it.
- Another version of the package: the script stops. `--force` installs anyway, after a backup; the program may then not start.

**For maintainers:** [FuriLabs/phoc@998aaee](https://github.com/FuriLabs/phoc/commit/998aaeeb5db3eb74f040beb1523202780e8eb150), `src/render.c` `view_render_to_buffer_iterator()`: a second `wlr_matrix_project_box()` drops the transform (FuriLabs and Droidian only). `src/layer-shell-effects.c` `draggable_layer_surface_handle_commit()` and `src/layer-shell.c` `arrange_layer()`: a new folded margin starts a slide although nothing moves. `panel-flash.patch` also applies to upstream main (822c0fb, 2026-12-22) as it is, untested there.
