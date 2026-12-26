#!/bin/sh
# Wallpapers in the size of the screen instead of 4096 x 4096. The picture in use takes about 10 MB of memory instead of 64 to 256 MB.
# sh patch.sh check     shows how many are too large and which one is in use, changes nothing
# sh patch.sh install   makes small pictures and puts a link to them in the place of each large one, the large files are deleted
# sh patch.sh status    shows the present state
# sh patch.sh undo      fetches the original pictures again (needs the internet) and removes the small ones
# Names and settings stay as they are. Updates of the packages keep the links. The size is the longer side of the built-in screen, so that a picture
# fills it upright and in landscape; SIZE=1920 for example sets it by hand, for a monitor. For Debian and its relatives, with GNOME or Phosh.
set -eu
export LC_ALL=C
R=${ROOT:-}
FROM=/usr/share/backgrounds
TO=/usr/local/share/backgrounds/lean
CONF=/etc/dpkg/dpkg.cfg.d/lean-wallpapers
if [ -z "${SIZE:-}" ]; then # the longer side of the built-in screen; phones with an Android kernel do not say it here: 1600
  SIZE=$(cat /sys/class/drm/card*-DSI-*/modes /sys/class/drm/card*-eDP-*/modes /sys/class/drm/card*-LVDS-*/modes 2> /dev/null | tr 'x' '\n' | grep -E '^[0-9]+$' | sort -n | tail -1)
  [ "${SIZE:-0}" -ge 720 ] || SIZE=1600
fi

die() { printf 'STOP: %s\n' "$*" >&2; exit 1; }
case ${1:-} in check|install|status|undo) ;; *) echo "usage: sh patch.sh check|install|status|undo"; exit 2 ;; esac
for c in ffmpeg ffprobe dpkg-divert; do command -v $c > /dev/null || die "the command $c is missing."; done
ffmpeg -v error -filters 2> /dev/null | grep -q ' zscale ' && ffmpeg -v error -decoders 2> /dev/null | grep -qiE 'jxl|jpegxl' || die "this ffmpeg cannot read JPEG XL or convert colours."
case $1 in install|undo) [ "$(id -u)" = 0 ] || exec sudo -- env "ROOT=$R" "SIZE=$SIZE" sh "$0" "$@" ;; esac
divert() { dpkg-divert ${R:+--root="$R"} --local --rename --divert "$2.large" "$1" "$2" > /dev/null; }
probe() { ffprobe -v error -select_streams v:0 -show_entries stream="$2" -of csv=p=0:s=x "$1" 2> /dev/null | head -1; }
big() { d=$(probe "$1" width,height); w=${d%x*} h=${d#*x}; [ -n "$w" ] && [ $((w < h ? w : h)) -gt "$SIZE" ]; }
large() { find "$R$FROM" -type f \( -name '*.jxl' -o -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' -o -name '*.webp' \) | sort | while IFS= read -r f; do ! big "$f" || printf '%s\n' "${f#"$R"}"; done; }
linked() { [ -f "$R$CONF" ] && sed -n 's/^path-exclude=//p' "$R$CONF" || true; }
small_of() { printf '%s/%s.jpg' "$TO" "$(printf '%s' "${1#"$FROM"/}" | sed 's/\.[^.]*$//; s#/#-#g')"; }
shrink() { # colours of wide-gamut pictures are converted, JPEG has none of its own here
  t=$2.part.jpg; d=$(probe "$1" width,height); w=${d%x*} h=${d#*x}
  if [ "$w" -gt "$h" ]; then w=$(((w * SIZE / h + 1) / 2 * 2)) h=$SIZE; else h=$(((h * SIZE / w + 1) / 2 * 2)) w=$SIZE; fi
  p=$(probe "$1" color_primaries); r=$(probe "$1" color_transfer); case $p in smpte432|bt2020) ;; *) p=bt709 ;; esac; case $r in bt709) ;; *) r=iec61966-2-1 ;; esac
  ffmpeg -nostdin -v error -y -i "$1" -frames:v 1 -vf "format=gbrp16le,zscale=w=$w:h=$h:filter=lanczos:pin=$p:tin=$r:min=gbr:rin=full:p=bt709:t=iec61966-2-1:m=gbr:r=full:dither=error_diffusion,format=gbrp,format=yuvj444p" \
    -q:v 2 "$t" && [ -n "$(probe "$t" width)" ] && chmod 644 "$t" && mv "$t" "$2" || { rm -f "$t"; return 1; }
}
state() {
  n=0 bad=0; for f in $(linked); do if [ -L "$R$f" ] && [ -s "$R$(readlink "$R$f")" ]; then n=$((n + 1)); else bad=$((bad + 1)); fi; done
  [ $((n + bad)) = 0 ] && echo "not installed" || echo "$n pictures replaced by small ones$([ $bad = 0 ] || echo ", $bad links are missing: run install again")"
  if [ -z "$R" ] && command -v gsettings > /dev/null && [ "$(id -u)" != 0 ]; then
    for k in picture-uri picture-uri-dark; do p=$(gsettings get org.gnome.desktop.background $k | sed "s/^'file:\/\///; s/'\$//"); echo "in use, $(echo $k | sed 's/.*dark/dark/; s/picture-uri/light/'): $p $([ -e "$p" ] && probe "$p" width,height || true)"; done
  fi
}

case $1 in
check) state; echo "$(large | wc -l) pictures are larger than needed ($SIZE pixels), $(du -sh "$R$FROM" | cut -f1) in the folder." ;;
status) state ;;
install)
  mkdir -p "$R$TO" "$R$(dirname "$CONF")"; list=$(large)
  for f in $list; do
    s=$(small_of "$f"); [ -s "$R$s" ] || shrink "$R$f" "$R$s" || { echo "left as it is, cannot be read: $f" >&2; continue; }
    linked | grep -qxF "$f" || printf 'path-exclude=%s\n' "$f" >> "$R$CONF"      # updates do not unpack the large file any more
    [ -f "$R$f.large" ] && rm -f "$R$f" || divert --add "$f"                      # and leave the link alone
    ln -s "$s" "$R$f.new" && mv "$R$f.new" "$R$f" && rm -f "$R$f.large"
  done
  state; echo "small pictures: $(du -sh "$R$TO" | cut -f1), left in the folder: $(du -sh "$R$FROM" | cut -f1)" ;;
undo)
  [ -f "$R$CONF" ] || die "not installed."
  pk=''; for f in $(linked); do for p in $(dpkg-query ${R:+--admindir="$R/var/lib/dpkg"} -S "$f" 2> /dev/null | grep -vE '^(local )?diversion' | sed 's/: .*//' | tr -d ','); do case " $pk " in *" $p "*) ;; *) pk="$pk $p" ;; esac; done; done
  if [ -z "$R" ]; then echo "Fetching again:$pk"; apt-get install --reinstall --download-only -y $pk > /dev/null || die "the originals cannot be fetched, is there internet? Nothing was changed."; fi
  for f in $(linked); do rm -f "$R$f" "$R$f.large"; divert --remove "$f"; done
  rm -f "$R$CONF"; rm -rf "$R$TO"
  if [ -z "$R" ]; then apt-get install --reinstall -y $pk > /dev/null || die "run: sudo apt install --reinstall$pk"; else echo "now reinstall:$pk"; fi
  state ;;
esac
