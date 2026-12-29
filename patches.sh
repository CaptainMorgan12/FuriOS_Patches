#!/bin/sh
# All patches of this folder in one place.
# sh patches.sh                     a menu: shows the state of every patch, installs, renews or removes the chosen ones
# sh patches.sh status              only shows the state, changes nothing
# sh patches.sh install --all       installs what is missing and renews what is older, damaged or incomplete, leaves the rest alone
# sh patches.sh install --update    renews only what is already installed
# sh patches.sh install <names>     only these, also optional ones
# sh patches.sh undo <names>        puts the original files of these back
# --no-prompt asks nothing. ROOT=<folder> works on a mounted FuriOS file system instead of the running one.
# Every patch keeps its own patch.sh with check, install, status and undo. This script only calls them.
set -u
export LC_ALL=C
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=${ROOT:-}

# States: ok, renew, repair (damaged: original back, then installed again), missing, held (another one of its group is there), unfit
# Name, kind: yes = belongs to "all", opt = only on purpose; group: only one of a group can be installed; restart: phone, no
LIST='
phoc-rotation-fixes yes - phone
phosh-switcher-cards yes phosh phone
phosh-home-bar-landscape opt phosh phone
phosh-rotation-fixes opt phosh phone
keyboard-lower-split yes - no
android-rotation yes - no
andromeda-composer-watchdog yes - phone
android-autostart-wait-for-keyboard yes - no
ofono2mm-signal-icon yes - phone
signal-strength-scale yes - phone
ofono2mm-band-71 opt - phone
wifi-dhcp-broadcast yes - phone
lean-wallpapers yes - no
'

usage() { sed -n '3,9p' "$0" | sed 's/^# //'; exit 2; }
names() { echo "$LIST" | awk 'NF { print $1 }'; }

CMD='' WHICH='' ASK=yes
for a in "$@"; do
  case $a in
    status|install|undo) [ -z "$CMD" ] || usage; CMD=$a ;;
    --all) WHICH=all ;;
    --update) WHICH=update ;;
    --no-prompt) ASK='' ;;
    *) names | grep -qx -- "$a" || { echo "There is no patch $a here." >&2; usage; }
       WHICH="$WHICH $a" ;;
  esac
done
if [ -z "$CMD" ]; then
  if [ -n "$WHICH" ]; then usage; fi
  if [ -t 0 ] && [ -t 1 ]; then CMD=menu; else CMD=status; fi
fi
case $CMD in install|undo) [ -n "$WHICH" ] || usage ;; esac
if [ $CMD = undo ]; then case $WHICH in all|update) usage ;; esac; fi
if [ "$(id -u)" != 0 ]; then
  command -v sudo > /dev/null || { echo "STOP: sudo is missing, run this as root." >&2; exit 1; }
  exec sudo -- env "ROOT=$ROOT" sh "$HERE/$(basename "$0")" "$@"
fi
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
trap 'exit 1' HUP INT TERM

run() { # <patch> <command> [--force]: output of its patch.sh, without questions
  set -- "$1" "$2" "$W/$1.$2" "${3:-}"
  if [ "$1" = lean-wallpapers ]; then ROOT=$ROOT sh "$HERE/$1/patch.sh" "$2" > "$3" 2>&1 < /dev/null
  else ROOT=$ROOT sh "$HERE/$1/patch.sh" "$2" --no-prompt $4 > "$3" 2>&1 < /dev/null; fi
}
reason() { # <file>: why a patch.sh stopped
  a=$(sed -n 's/^STOP: //p' "$1" | head -1)
  [ -n "$a" ] || a=$(grep -v '^ *$' "$1" | tail -1)
  echo "${a:-no reason given}"
}

look() { # <patch>: sets st to one of the states above and says why in text
  n=$1 st='' text=''
  if [ ! -f "$HERE/$n/patch.sh" ]; then st=unfit text='folder is missing here'; return; fi
  run "$n" status
  if [ "$n" = lean-wallpapers ]; then
    text=$(head -1 "$W/$n.status")
    case $text in
      'not installed'*)
        st=missing
        if run "$n" check && grep -q '^0 ' "$W/$n.check"; then st=ok text='nothing to do, no large pictures'; fi ;;
      *'links are missing'*) st=renew ;;
      *replaced*) st=ok ;;
      *) st=unfit ;;
    esac
    return
  fi
  text=$(sed -n 's/^Status: //p' "$W/$n.status" | head -1)
  case $text in
    'installed, revision '*) st=ok text=${text%.} ;;
    'installed, but not by this script'*) st=renew text='installed by hand, not registered' ;;
    'installed under old names'*|'installed, partly under old names'*) st=renew text='installed under old names' ;;
    *'is installed, this folder has'*) st=renew text=${text%%:*} ;;
    'only partly installed'*) st=renew text='only partly installed' ;;
    'gone, '*) st=renew text='replaced, for example by a FuriOS update' ;;
    'not installed. '*' is installed instead'*) st=held text=${text%%:*} ;;
    'not installed'*) st=missing text='not installed' ;;
    *) st=unfit text=$(grep -m1 '^STOP' "$W/$n.status" || echo 'state unknown') ;;
  esac
  # Files that belong to another version: patch.sh would refuse them
  if [ $st = missing ] || [ $st = renew ]; then
    if ! run "$n" check; then
      why=$(reason "$W/$n.check")
      case $text in
        replaced,*) # The package is still the right one, so it was not an update: the file is damaged
          if grep -q '^Package .*: the version this was made for' "$W/$n.status"; then st=repair text='damaged or changed by something else'
          else st=unfit text='replaced by a FuriOS update, this patch is for another version'; fi ;;
        'not installed') st=unfit text="does not fit: $why" ;;
        *) st=unfit text="$text, but: $why" ;;
      esac
    fi
  fi
}

scan() { # all patches to $W/list: name, kind, group, restart, state, text
  : > "$W/list"
  echo "$LIST" | while read -r n kind group needs; do
    [ -n "$n" ] || continue
    look "$n"
    printf '%s|%s|%s|%s|%s|%s\n' "$n" "$kind" "$group" "$needs" "$st" "$text" >> "$W/list"
  done
  # One of a group is there: the others are out of the question
  for g in $(cut -d'|' -f3 "$W/list" | grep -v '^-$' | sort -u); do
    has=$(awk -F'|' -v g="$g" '$3 == g && ($5 == "ok" || $5 == "renew" || $5 == "repair") { print $1; exit }' "$W/list")
    [ -n "$has" ] || continue
    awk -F'|' -v OFS='|' -v g="$g" -v has="$has" '$3 == g && $1 != has { $5 = "held"; $6 = "not needed, " has " is installed" } { print }' "$W/list" > "$W/list.new"
    mv "$W/list.new" "$W/list"
  done
}

table() {
  i=0
  cols=$(stty size 2>/dev/null | cut -d' ' -f2)
  while IFS='|' read -r n kind group needs st text; do
    i=$((i + 1))
    case $st in ok) m='ok' ;; renew|repair) m='renew' ;; missing) m='-' ;; held) m='' ;; *) m='!' ;; esac
    if [ $st = missing ] && [ $kind = opt ]; then text="$text (optional, see its README)"; fi
    if [ "${cols:-0}" -gt 0 ] && [ "$cols" -lt 100 ]; then      # a phone in portrait: two lines
      printf '%2d  %-5s  %s\n' $i "$m" "$n"
      echo "$text" | fold -s -w $((cols > 20 ? cols - 12 : 20)) | sed 's/^/           /'
    else printf '%2d  %-5s  %-35s  %s\n' $i "$m" "$n" "$text"; fi
  done < "$W/list"
}
field() { awk -F'|' -v n="$1" -v f="$2" '$1 == n { print $f }' "$W/list"; }
to_renew() { awk -F'|' '$5 == "renew" || $5 == "repair" { print $1 }' "$W/list"; }
to_add() { awk -F'|' '$5 == "missing" && $2 == "yes" { print $1 }' "$W/list"; }

reboot='' failed='' done=''
install() { # <patches>
  for n in "$@"; do
    state=$(field "$n" 5)
    if [ "$state" = ok ]; then echo "$n: already installed and up to date"; continue; fi
    right=$(grep -c '^  /.*: patched$' "$W/$n.status")
    files=$(grep -c '^  /' "$W/$n.status")
    if [ "$state" = repair ]; then run "$n" undo --force || :; fi
    if run "$n" install; then
      echo "$n: installed"
      done=yes
      # Only written down, the files were right already: no restart
      if [ "$right" != "$files" ] || [ "$files" = 0 ]; then
        if [ "$(field "$n" 4)" = phone ]; then reboot=yes; fi
      fi
      if [ "$n" = android-rotation ]; then echo "  Next: Settings > Android, switch Android on, with the phone upright."; fi
    else
      echo "$n: NOT installed. $(reason "$W/$n.install")"
      failed=yes
    fi
  done
}
undo() { # <patches>
  for n in "$@"; do
    if run "$n" undo; then
      echo "$n: $(grep -m1 -E '^(Undone|Not installed)' "$W/$n.undo" || echo removed)"
      if grep -q '^Undone' "$W/$n.undo"; then
        done=yes
        if [ "$(field "$n" 4)" = phone ]; then reboot=yes; fi
      fi
    else
      echo "$n: NOT removed. $(reason "$W/$n.undo")"
      failed=yes
    fi
  done
}
show() { echo "Looking at the patches ..."; scan; echo; table; }
finish() {
  if [ -n "$reboot" ] && [ -n "$ROOT" ]; then echo "The change takes effect with the next start of that system."
  elif [ -n "$reboot" ]; then
    echo "Restart the phone once for the changes. It closes all apps, stops Android and ends a call. Save open work first."
    if [ -n "$ASK" ] && [ -t 0 ]; then
      printf 'Restart the phone now? [y/N] '
      read -r a || a=
      case $a in y|Y|yes|Yes) sync; systemctl reboot ;; esac
    fi
  elif [ -n "$done" ]; then echo "No restart needed."; fi
}
pick() { # <numbers or names>: the names, or nothing if one of them is wrong
  for a in "$@"; do
    case $a in
      *[!0-9]*) names | grep -x -- "$a" || return 1 ;;
      *) a=$(names | sed -n "${a}p"); [ -n "$a" ] || return 1; echo "$a" ;;
    esac
  done
}

case $CMD in
status) show; exit 0 ;;
install)
  show
  echo
  case $WHICH in
    all) todo="$(to_renew) $(to_add)" ;;
    update) todo=$(to_renew) ;;
    *) todo=$WHICH ;;
  esac
  if [ -z "$(echo $todo)" ]; then echo "Nothing to do."; exit 0; fi
  install $todo
  echo; show; echo; finish
  [ -z "$failed" ]; exit ;;
undo)
  scan
  undo $WHICH
  echo; show; echo; finish
  [ -z "$failed" ]; exit ;;
esac

# The menu
show
while :; do
  need=$(echo $(to_renew) $(to_add))
  echo
  echo "Install or renew: the number of a patch, or several like 2 5"
  if [ -n "$need" ]; then echo "  a       all that is needed: $need"
  else echo "  a       all that is needed (nothing at the moment)"; fi
  echo "  u       only renew what is already installed"
  echo "Remove:   r and the number, like r 5"
  echo "Leave:    q"
  printf 'Choice: '
  read -r line || line=q
  set -f; set -- $line; set +f
  [ $# -gt 0 ] || continue
  echo
  case $1 in
    q|Q) break ;;
    a|A|all|All) if [ -n "$need" ]; then install $need; else echo "Nothing to do."; continue; fi ;;
    u|U) need=$(to_renew); if [ -n "$need" ]; then install $need; else echo "Nothing to do."; continue; fi ;;
    r|R)
      shift
      if [ $# -gt 0 ] && what=$(pick "$@"); then undo $what; else echo "Which one? For example: r 5"; continue; fi ;;
    *) if what=$(pick "$@"); then install $what; else echo "Not understood: $line"; continue; fi ;;
  esac
  echo; show
done
finish
