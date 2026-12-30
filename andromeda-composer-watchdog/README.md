# andromeda-composer-watchdog

FuriOS no longer stops Android's display program after every start.

**Works on:** Andromeda, the Android of FuriOS. It does not work with Waydroid, which does not have this service.

**The problem:** 5 seconds after Android has started, FuriOS checks whether its display program (the composer) is running. The check itself is faulty and never finds it. So FuriOS stops a program that works.

| | Without it | With it |
|---|---|---|
| After every start of Android | The display program is stopped, although it works | It is stopped only if it does not answer |
| What can be noticed | Android sometimes has no internet, or parts of it restart | Android starts undisturbed |

**What the patch does:** it repairs the check in `/usr/lib/andromeda/tools/actions/statechange_server.py`. FuriOS now also asks up to 5 times within 17 seconds before it stops anything.

- [`patches/composer-check.patch`](patches/composer-check.patch): the whole change

Lines with `-` are the original, lines with `+` are the patched version.

## Install

With the [menu](../README.md#install), entry "Android rotation" (together with [android-rotation](../android-rotation/)), or only this one:

```sh
cd andromeda-composer-watchdog
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install
```

Keep the folder complete: the script needs the files next to it.

Then restart the phone; the script offers it.

## Undo

```sh
sh patch.sh undo
```

This puts the saved original back. Then restart the phone, as after the installation.

`sh patch.sh status` shows whether the patch is active.

## Environment

| | |
|---|---|
| Package | `andromeda` 2.0.3+git20261127210801.92a235f.forky.production |
| Original `/usr/lib/andromeda/tools/actions/statechange_server.py` | sha256 `08d2c7ca7adba0ef…` |
| Source | [FuriLabs/andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f3639bfe5a2813522fbd1a39b3a6611d6f) |

**On the phone:** FLX1s, FuriOS 14 forky, 2026-12-24: at least three starts of Android, a healthy composer was never killed.  
**On a PC:** crashing and hanging composers, simulated; no running Android. `patch.sh` has run on the phone as `install`, `undo` only on a PC (emulated FuriOS).

## Good to know

- Android's display program can still crash by itself at a start ("threadpool cannot be shrunk"). [android-rotation](../android-rotation/) contains a fix for that.
- An update of `andromeda` replaces the file, and the old fault returns. Run `status` after an update, then `install` again.
- If the version of the file on the phone is a different one, the script tries the change anyway and installs it only if every line fits. A warning is shown then.
- One safeguard in the new code (it leaves a newer container alone) works only together with [pull request 15](https://github.com/FuriLabs/andromeda/pull/15) of FuriLabs/andromeda, which the test phone had. Without it, that safeguard does nothing. The rest works.

## For maintainers

[FuriLabs/andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f3639bfe5a2813522fbd1a39b3a6611d6f), `tools/actions/statechange_server.py`, `monitor_composer`: pipe and redirection are passed to `lxc-attach … lshal` as arguments. Also a single check after 5 s meets a composer that init has just restarted.
