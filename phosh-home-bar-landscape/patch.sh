#!/bin/sh
# Higher home bar in landscape, for phones on which holding it does not open the keyboard there. Contains phosh-switcher-cards.
# sh patch.sh check     looks whether the patch fits, changes nothing
# sh patch.sh install   saves the original files, then changes them
# sh patch.sh status    shows what is installed
# sh patch.sh undo      puts the original files back
# It asks for your password (sudo). --force and --no-prompt: see README.md.
# ROOT=<folder> works on a mounted FuriOS file system instead of the running one.

NAME=phosh-home-bar-landscape
REVISION=1.10
PACKAGE=phosh
VERSION=0.58.0-1+furios0+git20261019163634.bf5f21f.forky.production
PATCHES=''
# kind, packaged file, file, mode, sha256 of the original, sha256 when patched
ITEMS='
file prebuilt/phosh /usr/libexec/phosh 755 a6122daa18319e469eb004b9621c03f9618b699417301463ae3b5ab28929bfbc e96406e17e2baf69d515459ea5298cc47614f99181455af720bf2dceac6565d2
'
# phosh-rotation-fixes, phosh-switcher-cards and earlier versions of this patch
OLDER='4251666506bb802dd3bd1b2bc77ead8674c7e54a225e6dfe2607313e9467aa7a a2ad1b1589072785bdd789a7b79192ccd397a2bb44d903f6c6af028e838dc97d a1dfd779dc732950145bd9a6a27c54c4e7b64f4d2300d3a7f71cc03e0a91735d 9d54116d949e712230608f82b8a2a02559dcdf4f997f23550cc65f3d3b780a5b 42453db2f7b1fefe3da7c2c6566e6a29fb16625935679429143b0f6b3554fabf ca5f1cffac1130ce98439f295e3bf7a20903c5b8fbdba8578aca9c74d080153f 711ae7ee7fb6f94ef8b62ad90d7792a448da983e230fffe72b2d66bb7ab1e8fe 9f8949ab7be7f66e7b77b5df24a2c9e8579f049ee92499a5c5c5887b3355b1b6 eb57b0cc43ca9ff6f5c95e77485df5e83484e97768591e990264d26ac6da6c14 61a4e65b9d38c4fb3f013fa8332040aca8cafb32345371cc234f9ff6f2322a4b efff12ca0c4ed1165f322f78f4aa512ed83e47237b30ff8c4643e2bf4a5727b3 1ed0367ada79ad7ce582032f78fc21ebaab7535a217d6f914fcd4239c4d8a94b 671afa6437735c0e9059852bcf9314a52f776d453d6a7bdebb0a10faf228fdd3 5966b5b3f197d07c94862cf7d9112113d6c327fa8184e9998dc095124b59ee06 45d53dd9510b5e1b6e8b5f8fb75597b7e7acd88fb5c40eaeeb82a1dc8a61fdfa'
NEEDS='' FOLDERS='' OLD_NAMES=''
FORCE_WHY='The packaged phosh was built from another version than yours and may not start or lack newer fixes.'
SERVICE=''

my_original() { # <to>: the original kept by an earlier installation, if there is one
  for f in "$ROOT"/var/lib/*/phosh.stock; do
    if [ "$(sum "$f")" = "a6122daa18319e469eb004b9621c03f9618b699417301463ae3b5ab28929bfbc" ]; then cp -p "$f" "$1"; return; fi
  done
}
my_check() {
  if [ -z "$(version adaptation-furiphone-radon)" ] && [ -z "$FORCE" ]; then
    die "this is not a FuriPhone FLX1s. The packaged phosh was only tested there. (--force to go on)"
  fi
  if [ -z "$ROOT" ]; then      # does it start here at all?
    cp "$HERE/prebuilt/phosh" "$W/phosh"
    chmod 755 "$W/phosh"
    "$W/phosh" --version >/dev/null 2>&1 || die "the packaged phosh does not start on this system. Nothing was changed."
  fi
}
my_active() {
  [ -z "$ROOT" ] || return 0
  p=$(pgrep -o -x phosh) || { echo "no phosh is running"; return; }
  if [ "$(sha256sum < "/proc/$p/exe" | cut -d' ' -f1)" = "$(sum /usr/libexec/phosh)" ]; then echo active
  else echo "active after a restart of the shell"; fi
}
my_next() {
  echo "Next step: restart the phone, or only its shell. The running one keeps the old file."
  echo "By hand: sudo systemctl reboot. Quicker: sudo systemctl restart phosh.service. The screen then"
  echo "stays black for up to 15 seconds, and the shell may start twice; that is harmless."
  echo "One restart is enough for several patches."
  echo "WARNING: both close all open apps, unsaved work is lost. End calls and switch Android off first."
  if ! ask "Restart the phone now?" systemctl reboot; then
    ask "Restart only the shell now?" systemctl --no-block restart phosh.service || :
  fi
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

# Several patches can replace the same file, only one at a time. Their records tell which one did, and
# lead back to FuriLabs' file. No patch has to know the names of the others.
ALL=$ROOT/var/lib/furios-patches
holder() { # <path> <checksum>: another patch that put this file in place
  for m in "$ALL"/*/manifest; do
    if [ -f "$m" ] && [ "${m%/manifest}" != "$STATE" ] && awk -v p="$1" -v n="$2" '$3 == p && $2 == n { f = 1 } END { exit !f }' "$m"; then
      basename "${m%/manifest}"
      return
    fi
  done
}
origin() { # <path> <checksum> <to>: finds the original behind a file of ours, prints its checksum or unknown
  s=$2
  for a in 1 2 3 4 5; do
    a=$(cat "$ALL"/*/manifest 2>/dev/null | awk -v p="$1" -v n="$s" '$3 == p && $2 == n && $1 != n { print $1; exit }')
    [ -n "$a" ] || break
    s=$a
  done
  for b in "$ALL"/*/original/"$(basename "$1").$(printf %.12s "$s")"; do
    if [ "$(sum "$b")" = "$s" ]; then cp -p "$b" "$3"; echo "$s"; return; fi
  done
  echo unknown
}
release() { # what other patches wrote down about our files is out of date now
  for m in "$ALL"/*/manifest; do
    d=${m%/manifest}
    if [ ! -f "$m" ] || [ "$d" = "$STATE" ]; then continue; fi
    while read -r o n a; do grep -qF " $a " "$W/list" || echo "$o $n $a"; done < "$m" > "$W/rest"
    if [ ! -s "$W/rest" ]; then rm -rf "$d"
    elif ! cmp -s "$W/rest" "$m"; then cp "$W/rest" "$m"; fi
  done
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
    known=$orig
    rival=$(holder "$path" "$cur")
    if [ "$cur" = "$new" ]; then st=patched rival=''
    elif [ -n "$ours" ]; then st=older rival=''
    elif [ -n "$rival" ]; then
      orig=$(origin "$path" "$cur" "$o")
      if [ "$orig" = "$known" ]; then st=rival; else st=other; fi
    elif [ "$cur" = "$orig" ]; then st=original
    elif [ "$cur" = absent ]; then st=missing
    else
      case " $OLDER " in *" $cur "*) st=older ;; *) st=other orig=$cur ;; esac
    fi
    case $st in patched|older)
      if [ -n "$ours" ]; then
        orig=$(origin "$path" "$cur" "$o")
        if [ "$orig" != "$ours" ]; then mend=yes; fi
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
  total=0 patched=0 similar=0 other=0 missing=0 older=0 rival='' mend=''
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
      rival) a="from the patch $rival" ;;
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
  if [ -n "$mend" ]; then      # a file of another patch had been saved as the original
    for b in "$STATE"/original/*; do
      a=${b##*.}
      grep -q "^$a" "$STATE/manifest" || rm -f "$b"
    done
  fi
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
  elif [ -n "$rival" ]; then echo "OK, the patch can be installed. It replaces $rival, no undo needed."
  else echo "OK, the patch can be installed."; fi
}

do_install() {
  scan
  show
  if all_done && [ -f "$STATE/manifest" ] && [ -z "$mend" ]; then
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
  release
  sync
  if [ -n "$rival" ]; then echo "This replaces $rival."; fi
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
  if [ -n "$rival" ]; then
    rm -rf "$STATE"
    echo "Not installed, nothing to undo. $rival is installed: use the patch.sh of that folder."
    return
  fi
  if [ ! -f "$STATE/manifest" ] || [ -n "$mend" ]; then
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
  release
  rmdir "$ROOT/var/lib/furios-patches" 2>/dev/null || :
  sync
  echo "Undone."
  my_next undo
}

do_status() {
  scan
  show
  if [ -n "$rival" ]; then
    a="not installed. $rival is installed instead: 'install' replaces it, no undo needed"
  elif [ $older != 0 ] || [ -s "$W/dropped" ]; then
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
