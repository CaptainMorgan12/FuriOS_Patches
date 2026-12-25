# android-autostart-wait-for-keyboard

Android's autostart no longer crashes the shell while you type your password.

**Applies to:** Andromeda, the Android container of FuriOS. Does not work on plain Waydroid: it extends Andromeda's own autostart service.

**Problem:** after a start of the phone, with the on-screen keyboard unfolded on the lock screen, the shell crashes after about 15 seconds.

**Cause:** phosh crashes when `andromeda session start` runs while the keyboard is unfolded. The autostart runs it after a fixed 15 seconds. Why phosh crashes is not known.

**Change:** two new files: `/usr/local/libexec/furios-patches-wait-keyboard` and a drop-in for `andromeda-session.service` that runs it first. The service itself is not changed.

**Before:** Android starts after 15 seconds, whatever you are doing.  
**After:** with the keyboard unfolded, it starts once the keyboard has been folded for 10 seconds, usually after unlocking.

- [`patches/wait-for-keyboard.patch`](patches/wait-for-keyboard.patch): both files

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd android-autostart-wait-for-keyboard
sh patch.sh check      # looks whether it fits, changes nothing
sh patch.sh install
```

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

Nothing to restart: it takes effect with the next start of the phone.

## Undo

```sh
sh patch.sh undo
```

Removes the two files. Takes effect with the next start of the phone.

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `andromeda` 2.0.3+git20261127210801.92a235f.forky.production |
| Service | `andromeda-session.service` from andromeda 2.0.3 |
| Keyboard | phosh-osk-stevia 0.57.0-2 (D-Bus `sm.puri.OSK0`) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: two starts of the phone with the keyboard unfolded, no crash.  
**On a PC:** 11 cases with stand-ins for shell and keyboard. `patch.sh` itself has run only on a PC (emulated FuriOS).

## Notes

- Avoids the crash, does not repair it. Starting Android by hand while the keyboard is unfolded can still crash the shell.
- No polling: it waits for the keyboard's D-Bus signal. If the keyboard cannot be asked, Android starts as before.
- Only matters if "Auto start" is on in Settings > Android.
- Updates of `andromeda` do not touch the two files.

**For maintainers:** [FuriLabs/andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f3639bfe5a2813522fbd1a39b3a6611d6f), `andromeda-session.service`, `ExecStartPre=/usr/bin/sleep 15`: a fixed delay instead of a condition. The crash itself is in phosh.
