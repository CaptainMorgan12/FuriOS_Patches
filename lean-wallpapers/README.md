# lean-wallpapers

The same wallpapers, but in the size of the screen. This saves memory all the time and makes the wallpaper page in the settings open faster.

**Works on:** Debian-based phones with GNOME or Phosh, for example FuriOS. Needs `ffmpeg`. Tested on a FuriPhone FLX1s with gnome-backgrounds 51.

**The problem:** GNOME's wallpapers have 4096 x 4096 pixels. Unpacked, such a picture takes 64 to 256 MB of memory, although the screen of an FLX1s shows only 720 x 1600. Twice, right after a start, the phone's interface even grew beyond 1 GB while it loaded such a picture. The likely reason is a fault in the program that unpacks JPEG XL files.

**What the patch does:** it makes a small copy of every picture that is larger than needed and puts a link to it in the place of the large file, which is deleted. Names and settings stay the same, and the current wallpaper becomes smaller. Colours are converted correctly.

| Measured on an FLX1s | Before | After |
|---|---|---|
| Memory of the phone's interface (phosh) after a start | 418 MB | 271 MB |
| Wallpapers on the disk | 46 MB | 21 MB |

The first line was measured with one picture (`progress`) as a small JPEG. Other pictures save more or less.

## Install

```sh
cd lean-wallpapers
sh patch.sh check      # how many pictures are too large? changes nothing
sh patch.sh install    # takes about a minute
```

The pictures become as large as the longer side of the built-in screen, so they fill it upright and in landscape. For frequent use with a monitor, a larger size can be chosen, for example `SIZE=1920 sh patch.sh install` for Full HD.

No restart is needed. The memory is freed when a wallpaper is chosen again or the phone is restarted.

## Undo

```sh
sh patch.sh undo
```

This downloads the original pictures again from the system's package sources, so it needs the internet. If they cannot be downloaded, nothing is changed.

## Good to know

- Updates do not bring the large files back. The script uses two standard features of Debian for this: `dpkg-divert` and `path-exclude` (`/etc/dpkg/dpkg.cfg.d/lean-wallpapers`).
- If an update adds new wallpapers, run `install` again.
- On a 4K monitor the small pictures look softer.
- Personal photos are not touched. SVG pictures stay as they are.
- `dpkg -V gnome-backgrounds` reports the replaced files as changed.
