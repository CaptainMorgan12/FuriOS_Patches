# andromeda-composer-watchdog

FuriOS no longer stops Android's composer after every start.

**Works on:** Andromeda, the Android container of FuriOS. Waydroid does not have this service.

**Problem:** FuriOS checks 5 seconds after the start of Android whether the composer, Android's display program, is running. The check is faulty and never finds it, so FuriOS stops a program that works.

| | Without it | With it |
|---|---|---|
| After every start of Android | The composer is stopped | It is stopped only if it does not answer in up to 5 checks within 17 seconds |
| Effect | Android sometimes has no internet, or parts of it restart | Android starts undisturbed |

The patch changes `/usr/lib/andromeda/tools/actions/statechange_server.py`.

## Install

The [menu](../README.md#install) installs it together with [android-rotation](../android-rotation/) as entry "Android rotation". Without the menu:

```sh
cd andromeda-composer-watchdog
sh patch.sh check      # does it fit? changes nothing
sh patch.sh install    # needs the whole folder
```

Then restart the phone; the script offers it.

## Undo

```sh
sh patch.sh undo
```

The original comes back with the same restart. `sh patch.sh status` shows whether the patch is active.

## Limits

- The composer can still crash by itself at a start ("threadpool cannot be shrunk"). [android-rotation](../android-rotation/) contains a fix for that.
- An update of `andromeda` replaces the file, and the fault returns. Run `status`, then `install` again.
- Another version of the file is patched only if every line fits, with a warning.
- One safeguard leaves a newer container alone. It works only with [pull request 15](https://github.com/FuriLabs/andromeda/pull/15) of FuriLabs/andromeda, which the test phone had. Without it, the rest of the patch works.

## Tests

| Version | FLX1s | PC |
|---|---|---|
| 1.0 | 2026-12-24: at least three starts of Android, a working composer was never stopped | Simulated crashes and hangs of the composer |
| `patch.sh` | `install` | `install`, `undo` (emulated) |

**Not tested:** a running Android on the PC.

## Environment

| | |
|---|---|
| System | FuriOS 14 forky |
| Package | `andromeda` 2.0.3+git20261127210801.92a235f.forky.production |
| Original `/usr/lib/andromeda/tools/actions/statechange_server.py` | sha256 `08d2c7ca7adba0ef…` |
| Source | [FuriLabs/andromeda@92a235f](https://github.com/FuriLabs/andromeda/commit/92a235f3639bfe5a2813522fbd1a39b3a6611d6f) |

## For maintainers

The fault is in `monitor_composer`, `tools/actions/statechange_server.py`. The pipe and the redirection are passed to `lxc-attach … lshal` as arguments. In addition, a single check after 5 seconds can meet a composer that init has just restarted. The change is in [`composer-check.patch`](patches/composer-check.patch).
