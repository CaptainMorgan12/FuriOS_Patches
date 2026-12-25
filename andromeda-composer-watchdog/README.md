# andromeda-composer-watchdog

FuriOS no longer kills Android's working composer at every start of Android.

**Applies to:** Andromeda, the Android container of FuriOS. Does not work on plain Waydroid: the file and the service exist only in Andromeda.

**Problem:** after it was started, Android sometimes has no internet, or parts of it restart.

**Cause:** the check "is the composer up?" passes `2>/dev/null | grep` to `lshal` as plain arguments, without a shell. It never finds the composer and kills it 5 seconds after every start.

**Change:** `/usr/lib/andromeda/tools/actions/statechange_server.py`. The check runs in a shell and is repeated up to 5 times within 17 seconds, once per start of Android.

**Before:** a healthy composer is killed at every start.  
**After:** it is killed only if it really does not answer.

- [`patches/composer-check.patch`](patches/composer-check.patch): the whole change

Lines with `-` are the original, lines with `+` are the patched version.

## Install

```sh
cd andromeda-composer-watchdog
sh patch.sh check      # looks whether it fits, changes nothing
sh patch.sh install
```

Keep the folder together: `patch.sh` looks for its files (`patches/`, `prebuilt/`) next to itself; the folder can be anywhere.

Then restart the phone; the script offers it.

## Undo

```sh
sh patch.sh undo
```

Puts the saved original back. Same restart as after the installation.

`sh patch.sh status` shows the present state.

## Environment

| | |
|---|---|
| Package | `andromeda` 2.0.3+git20261127210801.92a235f.forky.production |
| Original `/usr/lib/andromeda/tools/actions/statechange_server.py` | sha256 `08d2c7ca7adba0ef…` |
| Source | [FuriLabs/andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f3639bfe5a2813522fbd1a39b3a6611d6f) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: at least three starts of Android, a healthy composer was never killed.  
**On a PC:** crashing and hanging composers, simulated; no running Android. `patch.sh` itself has run only on a PC (emulated FuriOS).

## Notes

- Android's composer can still crash by itself at a start ("threadpool cannot be shrunk"). The one in android-rotation has a fix for that.
- One guard in the new code (do not touch a newer container) only works together with [pull request 15](https://github.com/FuriLabs/andromeda/pull/15) of FuriLabs/andromeda, which the test phone had. Without it the guard does nothing, the rest works.
- Another version of the file: the script tries the diff and installs it only if every line fits, with a warning.
- An update of `andromeda` replaces the file; `status` shows it.

**For maintainers:** [FuriLabs/andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f3639bfe5a2813522fbd1a39b3a6611d6f), `tools/actions/statechange_server.py`, `monitor_composer`: pipe and redirection are passed to `lxc-attach … lshal` as arguments. Also a single check after 5 s meets a composer that init has just restarted.
