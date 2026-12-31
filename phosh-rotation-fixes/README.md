# phosh-rotation-fixes

**Replaced by [phosh-switcher-cards](../phosh-switcher-cards/)**, which contains the same three fixes. The rotation lock keeps its setting, the screen follows quick turns, and no app stays half turned in the app switcher. New installations should use that one.

An installed copy of this patch keeps working. The [menu](../README.md#install) shows "App switcher" with `update` and puts phosh-switcher-cards in its place, no undo needed. Then restart the phone.

What changes with phosh-switcher-cards:

- Apps in the app switcher are upright at once instead of after a moment, and their pictures fill the cards.
- The on-screen keyboard no longer opens behind Android apps.
- Memory with eight open windows was 526 MiB instead of 519 MiB, measured on a PC with version 1.0.

To keep this patch, do not choose `a`, `u` or number 2 in the menu. The folder gets no further changes.

## Undo

Enter `r 2` in the menu, or run in this folder:

```sh
sh patch.sh undo
```

FuriLabs' original comes back after a restart of the phone. `sh patch.sh status` shows whether the patch is active.

## Tests

| | FLX1s, 2026-12-24 | PC (emulated), phosh 0.59.0 |
|---|---|---|
| Rotation lock | Keeps its setting | Lost after unlocking in 0 of 19 checks (without the patch: 4 of 19) |
| Quick turns | The screen follows | Stuck in 0 of 80 (without the patch: 5 of 80) |
| Card of an Android app | Right after a turn | - |

## Environment

The system is FuriOS 14 forky, and the package is `phosh` 0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production. `prebuilt/phosh` replaces `/usr/libexec/phosh`. It is built from [FuriLabs/phosh@bf5f21f](https://github.com/FuriLabs/phosh/commit/bf5f21f568bcd4e9abc37b43a724bb3eb0072f5c) plus the three diffs in `patches/`. [phosh-switcher-cards](../phosh-switcher-cards/README.md#for-maintainers) describes the causes.
