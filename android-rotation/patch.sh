#!/bin/sh
# Android turns with the phone: full screen, sharp, touch in the right place.
# sh patch.sh check     looks whether the patch fits, changes nothing
# sh patch.sh install   saves the original files, then changes them
# sh patch.sh status    shows what is installed
# sh patch.sh undo      puts the original files back
# It asks for your password (sudo). --force and --no-prompt: see README.md.
# ROOT=<folder> works on a mounted FuriOS file system instead of the running one.

NAME=android-rotation
REVISION=1.2
PACKAGE=andromeda
VERSION=2.0.3+git20261127210801.92a235f.forky.production
PATCHES=android-files.patch
# kind, packaged file or name in the patch, file, mode, sha256 of the original, sha256 when patched
ITEMS='
text vendor/etc/furios-patches-rotation.sh /var/lib/andromeda/overlay/vendor/etc/furios-patches-rotation.sh 644 absent 9c97fff20c2d35e2ed0ed62ebdbabb6e09928a086b1f95068eb8fb1ae1022920
text vendor/etc/init/furios-patches-rotation.rc /var/lib/andromeda/overlay/vendor/etc/init/furios-patches-rotation.rc 644 absent f621c155252a01d4683078feecc791db8b1a877a582a9a2e60e73cffaf6c07f3
text vendor/etc/furios-patches-fill.sh /var/lib/andromeda/overlay/vendor/etc/furios-patches-fill.sh 644 absent 305f2a0fe0934a30273d3eba3470d6aa16a8501c25f51b6599d32d8072a5b53e
file prebuilt/furios-patches-fill.jar /var/lib/andromeda/overlay/vendor/etc/furios-patches-fill.jar 644 absent 03052d0a102743ecc6e5e8903e493e4ecd5dd63f51f2347d5763285b4d3b43bd
file prebuilt/hwcomposer.andromeda.so /var/lib/andromeda/overlay/vendor/lib64/hw/hwcomposer.andromeda.so 644 absent 0433588509d76723de63f86c5ed341264be1e1c6ce6b3c2b0e0766d604c7c648
'
NEEDS='This patch is for Andromeda, the Android container of FuriOS, not for Waydroid.'
FORCE_WHY='There is a composer of somebody else in the overlay folder.'
# Earlier builds of the packaged library
OLDER='9b7edf3b0b82e1a8854871b1d680e88dfede9fb6f0324ea8c5d5b57bc4abc2b9 820276d08c8643675be78744dd6029e8a490f159756826623d1910f5489ef77e'
OLD_NAMES='
93c50ae378968b92b688c54c754828a7d2e22d5ed5efd32e8178600154165666 /var/lib/andromeda/overlay/vendor/etc/init
a05be1cd23f8842742d0e131e5346d656689e98697408bc51d72b61aed025ca6 /var/lib/andromeda/overlay/vendor/etc
'
VENDOR=/var/lib/andromeda/overlay/vendor
FOLDER_GROUP=2000     # as in the image: root, group shell
FOLDERS="$VENDOR/lib64/hw $VENDOR/lib64 $VENDOR/etc/init $VENDOR/etc"
SERVICE=''
# vendor.img of andromeda-vendor-33 16+git20250826010151.c5c70ce, Android build 20-20250417
IMAGE_SUM=e1872e1a271a36947899f4ef2a1b61d1c971c77b9d449b40240e79ec6f7edf8c

image() {
  a=$(sed -n 's/^images_path *= *//p' "$ROOT/var/lib/andromeda/andromeda.cfg" 2>/dev/null | head -n 1)
  echo "$ROOT${a:-/usr/share/andromeda-images}/vendor.img"
}

# Changing these files while Android uses them can crash it. --force does not skip this.
android_off() {
  how="Settings > Android: switch \"Auto start\" off, then Android off. Then try again."
  if grep -qs andromeda/rootfs "$ROOT/proc/mounts"; then die "Android is running or still mounted. $how If it stays mounted, restart the phone."; fi
  [ -z "$ROOT" ] || return 0
  if [ -d /var/lib/andromeda/lxc ]; then
    a=$(lxc-info -P /var/lib/andromeda/lxc -n andromeda -sH 2>&1) || :
    case $a in *STOPPED*) ;; *) die "the Android container is not stopped ($a). $how" ;; esac
  fi
  user=${SUDO_USER:-root}
  [ "$user" != root ] || die "start this as your normal user, not as root: it has to look at your Android autostart."
  if [ -e "$(getent passwd "$user" | cut -d: -f6)/.android_enable" ]; then die "Android would start by itself. $how"; fi
  a=$(runuser -u "$user" -- env "XDG_RUNTIME_DIR=/run/user/$(id -u "$user")" systemctl --user show andromeda-session -p ActiveState --value 2>/dev/null) || :
  case $a in inactive|failed) ;; *) die "Android is being started (${a:-state unknown}). $how" ;; esac
}

my_check() {
  [ -d "$ROOT$VENDOR" ] || die "$VENDOR does not exist. Set up Android in Settings first."
  if grep -qsi '^mount_overlays *= *False' "$ROOT/var/lib/andromeda/andromeda.cfg"; then
    die "Andromeda does not use its overlay folders here (mount_overlays in andromeda.cfg), the files would have no effect."
  fi
  if [ "$(sum "$(image)")" != "$IMAGE_SUM" ] || [ -z "$(version adaptation-furiphone-radon)" ]; then
    echo "  $(image): another version than the tested one, or not a FuriPhone FLX1s"
    [ -n "$FORCE" ] || die "the packaged library was built for another Android image or phone, Android may not start with it. Nothing was changed. To install it anyway: --force"
    warn "--force: untested Android image or phone. If Android does not start: sh patch.sh undo"
  fi
  if [ "$(version phoc | cut -d+ -f1)" != 0.58.0-1 ]; then warn "another phoc than the tested one. If Android is upside down in landscape, see README.md."; fi
  if grep -qsF '"2>/dev/null", "|"' "$ROOT/usr/lib/andromeda/tools/actions/statechange_server.py"; then
    warn "FuriOS kills Android's composer at every start, this one too. Install andromeda-composer-watchdog as well."
  fi
  android_off
}
my_check_undo() { android_off; }
my_active() {
  if ! grep -qs andromeda/rootfs "$ROOT/proc/mounts"; then echo "active with the next start of Android"
  elif cmp -s "$ROOT$VENDOR/lib64/hw/hwcomposer.andromeda.so" "$ROOT/var/lib/andromeda/rootfs/vendor/lib64/hw/hwcomposer.andromeda.so"; then echo active
  else echo "but the running Android uses another library"; fi
}
my_status() {
  if [ "$patched" != 0 ] && [ "$(sum "$(image)")" != "$IMAGE_SUM" ]; then
    warn "FuriOS updated the Android image. This library now hides the newer one of the image: run undo."
  fi
}
my_next() {
  if [ "$1" = install ]; then
    echo "Next step: Settings > Android, switch Android on, with the phone upright. If all is well, also \"Auto start\"."
    return
  fi
  cat <<'NEXT'
Next step: Settings > Android, switch Android on. When it is up, give it back its own rotation settings:
  sudo andromeda shell -- wm fixed-to-user-rotation default
  sudo andromeda shell -- wm user-rotation lock 0
  sudo andromeda shell -- wm user-rotation free
NEXT
}

# ------------------------- the same in every patch.sh from here on -------------------------
set -eu
export LC_ALL=C
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=${ROOT:-}
FOLDER_GROUP=${FOLDER_GROUP:-0}
STATE=$ROOT/var/lib/furios-patches/$NAME

die() { printf 'STOP: %s\n' "$*" >&2; exit 1; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
hook() { if type "$1" >/dev/null 2>&1; then "$@"; fi; }

CMD='' FORCE='' ASK=yes
for a in "$@"; do
  case $a in
    check|install|undo|status) CMD=$a ;;
    --force) FORCE=yes ;;
    --no-prompt) ASK='' ;;
    *) CMD=''; break ;;
  esac
done
if [ -z "$CMD" ]; then
  echo "usage: sh patch.sh check|install|undo|status [--force] [--no-prompt]"
  exit 2
fi
for a in python3 sha256sum dpkg-query awk; do
  command -v "$a" >/dev/null || die "the command $a is missing."
done
for a in $(for f in $PATCHES; do echo "patches/$f"; done; echo "$ITEMS" | awk '$1 == "file" { print $2 }'); do
  [ -f "$HERE/$a" ] || die "$a is missing next to patch.sh. Nothing was changed. The script needs its whole folder, download all of it."
done
if [ "$(id -u)" != 0 ]; then
  command -v sudo >/dev/null || die "sudo is missing, run this as root."
  exec sudo -- env "ROOT=$ROOT" sh "$HERE/$(basename "$0")" "$@"
fi
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
trap 'exit 1' HUP INT TERM

sum() { if [ -f "$1" ]; then sha256sum < "$1" | cut -d' ' -f1; else echo absent; fi; }
version() { # of a package; empty if it is not installed (n) or only its configuration is left (c)
  dpkg-query --admindir="$ROOT/var/lib/dpkg" -W -f='${db:Status-Abbrev}${Version}' "$1" 2>/dev/null | sed -n 's/^.[^nc].//p'
}
noted() { # <path> <1 original|2 patched>: checksum written down by install
  if [ -f "$STATE/manifest" ]; then awk -v p="$1" -v n="$2" '$3 == p { print $n }' "$STATE/manifest"; fi
}
saved() { printf '%s/original/%s.%.12s' "$STATE" "$(basename "$1")" "$2"; }

# edit <from> <to> <name in the patch> <+|->: applies (+) or takes back (-) what patches/ says about
# one file. Every line must match, only the line numbers may differ.
edit() {
  for a in $PATCHES; do set -- "$@" "$HERE/patches/$a"; done
  python3 -I -B - "$@" <<'PY'
import os, re, sys
src, dst, name, way = sys.argv[1:5]
back = way == "-"

def hunks(patch):
    found, left, mine, old = [], [0, 0], False, ""
    for line in open(patch, encoding="utf-8", newline=""):
        if left[0] > 0 or left[1] > 0:
            if line[0] in " -":
                left[0] -= 1
                found[-1][2].append(line[1:])
            if line[0] in " +":
                left[1] -= 1
                found[-1][3].append(line[1:])
        elif line.startswith("--- "):
            old = line[4:].strip()
        elif line.startswith("+++ "):
            mine = name in (old[2:], line[4:].strip()[2:])
        elif line.startswith("@@ "):
            a, b, c, d = re.match(r"@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", line).groups()
            left = [int(b or 1), int(d or 1)]
            found.append([mine, (int(a), int(c)), [], []])
    return [h[1:] for h in found if h[0]]

text = None
if os.path.isfile(src):
    with open(src, encoding="utf-8", newline="") as f:
        text = re.findall(r"[^\n]*\n|[^\n]+", f.read())
used = 0
for patch in sys.argv[:4:-1] if back else sys.argv[5:]:
    out, pos, shift = [], 0, 0
    for at, old, new in hunks(patch):
        used += 1
        at = at[1] if back else at[0]
        if back:
            old, new = new, old
        if (text is None) != (not old):
            sys.exit(1)
        if 0 in (len(old), len(new)):       # the whole file is new, or goes away
            if text is not None and text != old:
                sys.exit(1)
            text, out = [], new
            continue
        guess = at - 1 + shift
        for i in sorted(range(pos, len(text) - len(old) + 1), key=lambda i: abs(i - guess)):
            if text[i:i + len(old)] == old:
                break
        else:
            sys.exit(1)
        out += text[pos:i] + new
        pos, shift = i + len(old), i - at + 1
    text = (out + text[pos:]) or None
if not used:
    sys.exit(1)
if text is not None:
    with open(dst, "w", encoding="utf-8", newline="") as f:
        f.writelines(text)
    if name.endswith(".py"):
        compile("".join(text), name, "exec")
PY
}

# look: compares one line of ITEMS with the phone. Sets st to original, similar (another version, the
# patch applies), other (it does not apply), older (from an earlier revision of ours), missing or
# patched, and orig and new to the checksums before and after. Results are in $W/orig and $W/new.
look() {
  cur=$(sum "$ROOT$path")
  o=$W/orig$path n=$W/new$path
  mkdir -p "${o%/*}" "${n%/*}"
  ours=''
  if [ "$cur" != absent ] && [ "$(noted "$path" 2)" = "$cur" ]; then ours=$(noted "$path" 1); fi
  if [ -n "$ours" ] && [ "$kind" = text ]; then
    # Our own file: the new one is made from the saved original, never from our own
    if [ "$ours" = absent ]; then b=$W/none
    else
      b=$(saved "$path" "$ours")
      [ "$(sum "$b")" = "$ours" ] || die "the saved original of $path is damaged. Use: sudo apt install --reinstall $PACKAGE"
    fi
    st=other
    if edit "$b" "$n" "$src" + 2>/dev/null; then
      if [ "$ours" = "$orig" ] && [ "$(sum "$n")" != "$new" ]; then die "the patch for $path is damaged, download it again."; fi
      new=$(sum "$n")
      if [ "$new" = "$cur" ]; then st=patched; else st=older; fi
    fi
    orig=$ours
  elif [ "$kind" = file ]; then
    [ "$(sum "$HERE/$src")" = "$new" ] || die "$src is damaged or was changed, download it again."
    cp "$HERE/$src" "$n"
    if [ "$cur" = "$new" ]; then st=patched
    elif [ -n "$ours" ]; then st=older
    elif [ "$cur" = "$orig" ]; then st=original
    elif [ "$cur" = absent ]; then st=missing
    else
      case " $OLDER " in *" $cur "*) st=older ;; *) st=other orig=$cur ;; esac
    fi
    case $st in patched|older)
      if [ -n "$ours" ]; then orig=$ours
      elif [ "$orig" != absent ]; then
        orig=unknown
        hook my_original "$o"
        if [ -f "$o" ]; then orig=$(sum "$o"); fi
      fi ;;
    esac
  elif edit "$ROOT$path" "$o" "$src" - 2>/dev/null; then
    st=patched new=$cur orig=$(sum "$o")
  elif [ "$cur" = absent ] && [ "$orig" != absent ]; then
    st=missing
  elif edit "$ROOT$path" "$n" "$src" + 2>/dev/null; then
    st=similar
    if [ "$cur" = "$orig" ]; then
      st=original
      [ "$(sum "$n")" = "$new" ] || die "the patch for $path is damaged, download it again."
    fi
    orig=$cur new=$(sum "$n")
  else
    st=other
  fi
}

scan() { # looks at all files, writes $W/list and counts
  total=0 patched=0 similar=0 other=0 missing=0 older=0
  : > "$W/list"
  while read -r kind src path mode orig new; do
    [ -n "$kind" ] || continue
    look
    echo "$st $orig $new $mode $path $kind $src" >> "$W/list"
    total=$((total + 1))
    case $st in
      patched) patched=$((patched + 1)) ;;
      similar) similar=$((similar + 1)) ;;
      other) other=$((other + 1)) ;;
      missing) missing=$((missing + 1)) ;;
      older) older=$((older + 1)) ;;
    esac
  done <<LIST
$ITEMS
LIST
  # Files of an earlier version of this patch, installed under other names
  : > "$W/old"
  while read -r a d; do
    [ -n "$a" ] || continue
    for f in "$ROOT$d"/*; do
      f=${f#"$ROOT"}
      if [ "$(sum "$ROOT$f")" = "$a" ] && ! grep -qF " $f " "$W/list"; then echo "$f" >> "$W/old"; fi
    done
  done <<LIST
$OLD_NAMES
LIST
  # Files of an earlier revision that this one no longer has
  : > "$W/dropped"
  if [ -f "$STATE/manifest" ]; then
    while read -r o n path; do
      grep -qF " $path " "$W/list" || echo "$o $n $path" >> "$W/dropped"
    done < "$STATE/manifest"
  fi
  had=$(cat "$STATE/revision" 2>/dev/null) || had=''
}

show() {
  echo "$NAME v$REVISION"
  v=$(version "$PACKAGE")
  if [ "$v" = "$VERSION" ]; then echo "Package $PACKAGE $v: the version this was made for."
  else echo "Package $PACKAGE ${v:-is not installed}. This was made for $VERSION."; fi
  while read -r st orig new mode path kind src; do
    case $st in
      original) if [ "$orig" = absent ]; then a='new file'; else a='original'; fi ;;
      similar) a='another version, the patch applies' ;;
      other) if [ "$kind" = file ]; then a='another version'; else a='another version, the patch does NOT apply'; fi ;;
      older) a="patched, ${had:+v}${had:-an earlier version}" ;;
      missing) a='NOT FOUND' ;;
      patched) a='patched' ;;
    esac
    echo "  $path: $a"
  done < "$W/list"
  while read -r a; do echo "  $a: from an earlier version of this patch"; done < "$W/old"
  while read -r o n a; do echo "  $a: from v$had, no longer needed"; done < "$W/dropped"
}

present() { [ -n "$(version "$PACKAGE")" ] || die "the package $PACKAGE is not installed.${NEEDS:+ $NEEDS}"; }

need_originals() { # stops if a file is patched and nobody knows the original
  a=$(awk '$2 == "unknown" { print $5 }' "$W/list")
  [ -z "$a" ] || die "the original of $a is not on this phone any more. Nothing was changed. Get it back with: sudo apt install --reinstall $PACKAGE=$VERSION"
}

judge() { # stops if the patch does not fit
  need_originals
  [ "$missing" = 0 ] || die "a file of $PACKAGE is missing, see above."
  if [ "$other" != 0 ]; then
    grep -q '^other .* text ' "$W/list" && die "the patch does not fit this version. Nothing was changed."
    [ -n "$FORCE" ] || die "$FORCE_WHY Nothing was changed. To replace it anyway, after a backup: --force"
    warn "--force: replacing a file of another version."
  fi
  if [ -z "$(version adaptation-furiphone-radon)" ]; then warn "this is not a FuriPhone FLX1s, the only phone this was tested on."; fi
  if [ "$similar" != 0 ]; then warn "another version than the tested one. The patch applies, but this combination is untested."; fi
}

folder() { # makes a folder with its parents and writes down the new ones
  if [ ! -d "$ROOT$1" ]; then
    folder "${1%/*}"
    mkdir "$ROOT$1"
    chown "0:$FOLDER_GROUP" "$ROOT$1"
    chmod 755 "$ROOT$1"
    echo "$1" >> "$STATE/folders"
  fi
}
put() { # <from> <to> <mode>: in one step; an existing file keeps its owner and mode
  cp "$1" "$2.furios-patches"
  if [ -e "$2" ]; then
    chown --reference="$2" "$2.furios-patches"
    chmod --reference="$2" "$2.furios-patches"
  else
    chown 0:0 "$2.furios-patches"
    chmod "$3" "$2.furios-patches"
  fi
  sync "$2.furios-patches"
  mv -f "$2.furios-patches" "$2"
  forget "$2"
}
forget() { # compiled copies of a Python file
  case $1 in *.py) rm -f "${1%/*}/__pycache__/$(basename "$1" .py)".*.pyc ;; esac
}

record() { # saves the originals and writes down the checksums, before anything is changed
  need_originals
  mkdir -p "$STATE/original"
  while read -r st orig new mode path kind src; do
    if [ "$1" = patched ]; then
      case $st in patched|older) new=$(sum "$ROOT$path") ;; *) continue ;; esac
    fi
    if [ "$orig" != absent ]; then
      b=$(saved "$path" "$orig")
      if [ "$(sum "$b")" != "$orig" ]; then
        if [ -f "$W/orig$path" ]; then f=$W/orig$path; else f=$ROOT$path; fi
        cp -p "$f" "$b"
        [ "$(sum "$b")" = "$orig" ] || die "could not save $path. Nothing was changed."
      fi
    fi
    echo "$orig $new $path" >> "$W/manifest"
  done < "$W/list"
  sync
  touch "$W/manifest"
  cp "$W/manifest" "$STATE/manifest.new"
  mv "$STATE/manifest.new" "$STATE/manifest"
}

now() { echo "$(cat /proc/sys/kernel/random/boot_id) $(cut -d. -f1 /proc/uptime)"; }

waiting() { # true while the program that uses the files is older than the installation
  [ -z "$ROOT" ] && [ -f "$STATE/time" ] || return 1
  read -r boot up < "$STATE/time"
  [ "$boot" = "$(now | cut -d' ' -f1)" ] || return 1
  [ -n "$SERVICE" ] || return 0
  pid=$(systemctl show -p MainPID --value "$SERVICE" 2>/dev/null) || return 0
  [ "${pid:-0}" -gt 0 ] || return 0
  start=$(sed 's/.*) //' "/proc/$pid/stat" | cut -d' ' -f20)
  [ $((start / $(getconf CLK_TCK))) -le "$up" ]
}

ask() { # <question> <command>: true if it was done. The default is no; without a terminal nothing is asked
  if [ -z "$ASK" ] || [ -n "$ROOT" ] || [ ! -t 0 ] || [ ! -t 1 ]; then return 1; fi
  printf '%s [y/N] ' "$1"
  shift
  read -r a || a=
  case $a in
    y|Y|yes|Yes) sync; "$@" ;;
    *) return 1 ;;
  esac
}
restart_phone() { # <why>
  echo "Next step: restart the phone, $1"
  echo "By hand: sudo systemctl reboot. One restart is enough for several patches."
  echo "A restart closes all apps, stops Android and ends a call. Save your work first."
  ask "Restart the phone now?" systemctl reboot || :
}

all_done() { [ "$patched" = "$total" ] && [ ! -s "$W/old" ] && [ ! -s "$W/dropped" ]; }

do_check() {
  scan
  show
  present
  hook my_check
  if all_done; then echo "Already patched."; return; fi
  judge
  if [ $older != 0 ]; then echo "OK, v$REVISION can be installed over ${had:+v}${had:-an earlier version}."
  else echo "OK, the patch can be installed."; fi
}

do_install() {
  scan
  show
  if all_done && [ -f "$STATE/manifest" ]; then
    echo "$REVISION" > "$STATE/revision"
    echo "Already installed."
    return
  fi
  present
  hook my_check
  judge
  # What this revision no longer has goes back to the original first
  while read -r orig new path; do
    if [ "$(sum "$ROOT$path")" = "$new" ]; then give_back; fi
  done < "$W/dropped"
  record all
  while read -r st orig new mode path kind src; do
    if [ "$st" != patched ]; then
      folder "${path%/*}"
      put "$W/new$path" "$ROOT$path" "$mode"
      now > "$STATE/time"
    fi
    [ "$(sum "$ROOT$path")" = "$new" ] || die "$path was not written correctly. Run: sh patch.sh undo"
  done < "$W/list"
  while read -r a; do rm -f "$ROOT$a"; done < "$W/old"
  echo "$REVISION" > "$STATE/revision"
  sync
  echo "Installed, v$REVISION. The original files are in ${STATE#"$ROOT"}."
  my_next install
}

give_back() { # $path gets its original $orig again, or goes away if there was none
  if [ "$orig" = absent ]; then rm -f "$ROOT$path"; forget "$ROOT$path"; return; fi
  [ "$(sum "$(saved "$path" "$orig")")" = "$orig" ] || die "the saved original of $path is damaged. Use: sudo apt install --reinstall $PACKAGE"
  put "$(saved "$path" "$orig")" "$ROOT$path" 644
}
pristine() { # true if the file is the one from the installed package
  m=$(md5sum < "$ROOT$1" | cut -d' ' -f1)
  grep -qsxF "$m  ${1#/}" "$ROOT/var/lib/dpkg/info/$PACKAGE.md5sums" ||
    dpkg-query --admindir="$ROOT/var/lib/dpkg" -W -f='${Conffiles}\n' "$PACKAGE" 2>/dev/null | grep -qxF " $1 $m"
}

reverse() { awk '{ a[NR] = $0 } END { for (i = NR; i; i--) print a[i] }' "$1"; }

do_undo() {
  hook my_check_undo
  scan
  if [ ! -f "$STATE/manifest" ]; then
    if [ $((patched + older)) = 0 ] && [ ! -s "$W/old" ]; then echo "Not installed, nothing to undo."; return; fi
    record patched
  fi
  # First decide for every file, in reverse order, then act
  : > "$W/do"
  reverse "$STATE/manifest" > "$W/back"
  while read -r orig new path; do
    cur=$(sum "$ROOT$path")
    if [ "$cur" = "$new" ]; then a=restore
    elif [ "$cur" = "$orig" ] || [ "$cur" = absent ]; then a=leave
    elif pristine "$path"; then a=leave; echo "  $path: replaced by a FuriOS update, stays as it is"
    elif grep -q "^patched .* $path text " "$W/list"; then a=edit; echo "  $path: changed since, only the patch is taken out"
    elif [ -n "$FORCE" ]; then a=force
    else die "$path was changed by something else since the installation. Nothing was changed. --force puts the saved original back and keeps a copy of the present file."; fi
    if { [ $a = restore ] || [ $a = force ]; } && [ "$orig" != absent ]; then
      [ "$(sum "$(saved "$path" "$orig")")" = "$orig" ] || die "the saved original of $path is damaged. Use: sudo apt install --reinstall $PACKAGE"
    fi
    echo "$a $orig $path" >> "$W/do"
  done < "$W/back"
  while read -r a orig path; do
    case $a in
      leave) continue ;;
      edit) if [ -f "$W/orig$path" ]; then put "$W/orig$path" "$ROOT$path" 644; continue; fi ;;
      force)
        mkdir -p "$ROOT/var/lib/furios-patches/changed"
        cp -p "$ROOT$path" "$ROOT/var/lib/furios-patches/changed/"
        echo "  $path: copy kept in /var/lib/furios-patches/changed" ;;
    esac
    give_back
  done < "$W/do"
  while read -r a; do rm -f "$ROOT$a"; done < "$W/old"
  if [ -f "$STATE/folders" ]; then FOLDERS="$(reverse "$STATE/folders") $FOLDERS"; fi
  for a in $FOLDERS; do rmdir "$ROOT$a" 2>/dev/null || :; done
  rm -rf "$STATE"
  rmdir "$ROOT/var/lib/furios-patches" 2>/dev/null || :
  sync
  echo "Undone."
  my_next undo
}

do_status() {
  scan
  show
  if [ $older != 0 ] || [ -s "$W/dropped" ]; then
    a="${had:+v}${had:-an earlier version} is installed, this folder has v$REVISION: 'install' replaces it, no undo needed"
  elif [ $patched = $total ]; then
    if [ -s "$W/old" ]; then a="installed, partly under old names: 'install' cleans that up"
    elif [ ! -f "$STATE/manifest" ]; then a="installed, but not by this script: 'install' takes it over, 'undo' removes it"
    else a="installed, v${had:-$REVISION}"; fi
    b=$(hook my_active)
    if [ -n "$b" ]; then a="$a, $b"
    elif waiting; then a="$a, active after a restart"; fi
  elif [ -s "$W/old" ]; then a="installed under old names: 'install' replaces them, 'undo' removes them"
  elif [ -f "$STATE/manifest" ] && [ $patched = 0 ]; then a="gone, a FuriOS update or something else replaced the files. 'install' tries again, 'undo' cleans up"
  elif [ $patched != 0 ]; then a="only partly installed: run 'install' again, or 'undo'"
  else a="not installed"; fi
  echo "Status: $a."
  hook my_status
}

"do_$CMD"
