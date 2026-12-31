# android-autostart-wait-for-keyboard

The phone's interface no longer crashes while the password is typed after a restart.

**Works on:** Andromeda, the Android container of FuriOS. Waydroid does not have this autostart. The patch is needed only if "Auto start" is on in Settings > Android.

**Problem:** Android starts by itself 15 seconds after the phone. If the on-screen keyboard is open at that moment, phosh, the phone's interface, crashes. The cause of the crash is not known.

| | Without it | With it |
|---|---|---|
| Start of Android | After 15 seconds | If the keyboard is open, after it has been closed for 10 seconds, usually after unlocking |

The patch adds `/usr/local/libexec/furios-patches-wait-keyboard` and an addition to `andromeda-session.service` that runs it first. The service itself is not changed.

## Install

The [menu](../README.md#install) installs it as entry "Android autostart". Without the menu:

```sh
cd android-autostart-wait-for-keyboard
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

It takes effect with the next start of the phone.

## Undo

```sh
sh patch.sh undo
```

This removes the two files and takes effect with the next start of the phone. `sh patch.sh status` shows whether the patch is active.

## Limits

- The patch avoids the crash and does not repair the cause. If Android is started by hand while the keyboard is open, phosh can still crash.
- If the keyboard does not answer, Android starts as before.
- Updates of `andromeda` do not touch the two files.

## Tests

| Version | FLX1s | PC |
|---|---|---|
| 1.0 | 2026-12-24: two starts of the phone with the keyboard open, no crash | 11 cases with stand-ins for phosh and keyboard |
| `patch.sh` | `install` | `install`, `undo` (emulated) |

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `andromeda` 2.0.3+git20261127210801.92a235f.forky.production, with `andromeda-session.service` |
| Keyboard | phosh-osk-stevia 0.57.0-2 (D-Bus `sm.puri.OSK0`) |
| Source | [FuriLabs/andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f3639bfe5a2813522fbd1a39b3a6611d6f) |

## For maintainers

`ExecStartPre=/usr/bin/sleep 15` in `andromeda-session.service` is a fixed delay instead of a condition. The crash is in phosh and happens when `andromeda session start` runs while the keyboard is open. The script waits for a signal of the keyboard and does not poll. Both files are in [`wait-for-keyboard.patch`](patches/wait-for-keyboard.patch).
