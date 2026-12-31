# lean-wallpapers

GNOME's wallpapers get the size of the screen. They need less memory, and the wallpaper page in Settings opens faster.

**Works on:** Debian-based phones with GNOME or Phosh, for example FuriOS. It needs `ffmpeg`.

**Problem:** the wallpapers have 4096 x 4096 pixels. Unpacked, one takes 64 to 256 MB of memory, although the screen of an FLX1s has 720 x 1600. Twice, right after a start, phosh grew beyond 1 GB while it loaded one. The likely reason is a fault in the program that unpacks JPEG XL files.

| Measured on an FLX1s | Before | After |
|---|---|---|
| Memory of phosh after a start, with one picture (`progress`) as a small JPEG | 418 MB | 271 MB |
| Wallpapers on the disk | 46 MB | 21 MB |

The script makes a small copy of every picture that is larger than needed. It deletes the large file and puts a link to the copy in its place. Names and settings stay the same, and colours are converted. Personal photos and SVG pictures are not touched.

## Install

The [menu](../README.md#install) installs it as entry "Small wallpapers". Without the menu:

```sh
cd lean-wallpapers
sh patch.sh check      # how many pictures are too large? changes nothing
sh patch.sh install    # takes about a minute
```

The pictures become as large as the longer side of the built-in screen. `SIZE=1920 sh patch.sh install` makes larger ones, here for a monitor with Full HD.

A restart is not needed. The memory is freed when a wallpaper is chosen again or the phone is restarted.

## Undo

```sh
sh patch.sh undo
```

This downloads the original pictures from the package sources of the system. If that fails, nothing is changed.

## Limits

- Updates do not bring the large files back. The script uses `dpkg-divert` and `path-exclude` (`/etc/dpkg/dpkg.cfg.d/lean-wallpapers`) for this.
- If an update adds new wallpapers, run `install` again.
- On a 4K monitor the small pictures look softer.
- `dpkg -V gnome-backgrounds` reports the replaced files as changed.

## Tests

| | FLX1s | PC |
|---|---|---|
| gnome-backgrounds 51 | `install`, values as in the table above | `install`, `undo`, two updates of the package |

**Not tested:** other phones.
