# android-autostart-wait-for-keyboard

The phone's interface no longer crashes while the password is typed after a restart.

**Works on:** Andromeda, the Android of FuriOS. It does not work with Waydroid, which does not have this autostart.

**The problem:** Android starts by itself 15 seconds after the phone. If the on-screen keyboard is open at that moment, the phone's interface (phosh) crashes. Why it crashes is not known.

| | Without it | With it |
|---|---|---|
| Start of Android | After 15 seconds, also while the password is being typed | If the keyboard is open, it waits until the keyboard has been closed for 10 seconds, usually after unlocking |

**What the patch does:** it adds two files, `/usr/local/libexec/furios-patches-wait-keyboard` and an addition to `andromeda-session.service` that runs it first. The service itself is not changed.

- [`patches/wait-for-keyboard.patch`](patches/wait-for-keyboard.patch): both files

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd android-autostart-wait-for-keyboard
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

Nothing to restart: it takes effect with the next start of the phone.

## Undo

```sh
sh patch.sh undo
```

This removes the two files. It takes effect with the next start of the phone.

`sh patch.sh status` shows whether the patch is active.

## Environment

| | |
|---|---|
| Package | `andromeda` 2.0.3+git20261127210801.92a235f.forky.production |
| Service | `andromeda-session.service` from andromeda 2.0.3 |
| Keyboard | phosh-osk-stevia 0.57.0-2 (D-Bus `sm.puri.OSK0`) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: two starts of the phone with the keyboard unfolded, no crash.  
**On a PC:** 11 cases with stand-ins for shell and keyboard. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## Good to know

- The patch avoids the crash, it does not repair the cause. If Android is started by hand while the keyboard is open, the interface can still crash.
- It is needed only if "Auto start" is on in Settings > Android.
- It waits for a signal from the keyboard instead of asking again and again. If the keyboard does not answer, Android starts as before.
- Updates of `andromeda` do not touch the two files.

## For maintainers

[FuriLabs/andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f3639bfe5a2813522fbd1a39b3a6611d6f), `andromeda-session.service`, `ExecStartPre=/usr/bin/sleep 15`: a fixed delay instead of a condition. The crash itself is in phosh. It happens when `andromeda session start` runs while the keyboard is unfolded.
