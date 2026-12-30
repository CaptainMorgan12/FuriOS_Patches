# phosh-rotation-fixes

**Replaced by [phosh-switcher-cards](../phosh-switcher-cards/)**, which contains the same three fixes: the rotation lock keeps its setting, the screen follows quick turns, and no app stays half turned in the app switcher. New installations: use that one.

**Where this patch is installed,** it keeps working. The [menu](../README.md#install) shows "App switcher" with `update` and puts phosh-switcher-cards in its place, no undo needed. Then restart the phone.

What is different after that:

- Apps in the app switcher are upright at once instead of after a moment, and their pictures fill the cards.
- The on-screen keyboard no longer opens behind Android apps.
- With eight open windows it needed about 7 MB more memory (526 instead of 519, measured on a PC with version 1.0). The size of the program is the same.

**To stay with this patch,** do not choose `a`, `u` or number 2 in the menu. The folder is kept for that and gets no further changes.

## Undo

`r 2` in the menu, or in this folder:

```sh
sh patch.sh undo
```

Puts FuriLabs' original back, then restart the phone. `sh patch.sh status` shows whether the patch is active.

## Environment

`phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production. The new `/usr/libexec/phosh`, `prebuilt/phosh`, is built from [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) plus the three diffs in `patches/`; the causes are described in [phosh-switcher-cards](../phosh-switcher-cards/README.md#for-maintainers).

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: rotation lock, quick turns, card of an Android app.  
**On a PC:** under emulation, with stand-ins for sensor and lock. With phosh 0.59.0, unpatched against patched: rotation lock lost after unlocking in 4 of 19 checks against 0, stuck after quick turns in 5 of 80 against 0.
