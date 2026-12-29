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
case ${BOX:-${LC_ALL:-${LC_CTYPE:-${LANG:-}}}} in *UTF-8*|*utf8*|yes) BOX=yes ;; *) BOX=no ;; esac     # lines for the table
export LC_ALL=C
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=${ROOT:-}

# States: ok, renew, repair (damaged: original back, then installed again), missing, held (another one of its group is there),
# wait (Android has to be off first, is tried every time), unfit
# Name, kind: yes = belongs to "all", opt = only on purpose; group: only one of a group can be installed; restart: phone, no; last: title in the table, up to 18 characters
LIST='
phoc-rotation-fixes yes - phone Screen rotation
phosh-switcher-cards yes phosh phone App switcher cards
phosh-home-bar-landscape opt phosh phone Higher home bar
phosh-rotation-fixes opt phosh phone Switcher basics
keyboard-lower-split yes - no Split keyboard
android-rotation yes - no Android rotation
andromeda-composer-watchdog yes - phone Android watchdog
android-autostart-wait-for-keyboard yes - no Android autostart
ofono2mm-signal-icon yes - phone Signal icon
signal-strength-scale yes - phone Signal strength
ofono2mm-band-71 opt - phone Band 71
wifi-dhcp-broadcast yes - phone WiFi connects fast
wifi-first-with-vpn yes - no WiFi before mobile
lean-wallpapers yes - no Small wallpapers
weather-landscape yes - no Weather landscape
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
  exec sudo -- env "ROOT=$ROOT" "BOX=$BOX" sh "$HERE/$(basename "$0")" "$@"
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
    'installed, v'*) st=ok text=${text%.} ;;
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
        *)
          st=unfit
          case $why in
            *'would start by itself'*) st=wait why='Switch "Auto start" off in Settings > Android.' ;;
            *'is running or still mounted'*|*'container is not stopped'*) st=wait why='Android is still running. Switch it off in Settings. If that is not enough, restart the phone.' ;;
            *'is being started'*) st=wait why='Android is just starting or stopping. Try again in a minute.' ;;
            *'is not on this phone any more'*) why='Its original file is missing. Choose its number for details.' ;;
            *) why=${why%%. *}; why=${why%.}. ;;
          esac
          if [ "$text" = 'not installed' ]; then text=$why; else text="Installed, not updated. $why"; fi ;;
      esac
    fi
  fi
}

scan() { # all patches to $W/list: name, kind, group, restart, state, text
  : > "$W/list"
  echo "$LIST" | while read -r n kind group needs title; do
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

# The table fits a phone in portrait, 38 characters. Not in a terminal: plain lines with all details
cols=80 B='' N='' G='' Y='' E=''
if [ -t 1 ] && [ "${TERM:-dumb}" != dumb ]; then
  B=$(printf '\033[1m') G=$(printf '\033[32m') Y=$(printf '\033[33m') E=$(printf '\033[1;31m') N=$(printf '\033[0m')
fi
if [ $BOX = yes ]; then H='─' V='│' TOP='┌ ┬ ┐' MID='├ ┼ ┤' END='└ ┴ ┘'; else H='-' V='|' TOP='+ + +' MID=$TOP END=$TOP; fi
width() { cols=$(stty size 2>/dev/null | cut -d' ' -f2); [ "${cols:-0}" -gt 0 ] || cols=80; }
say() { echo "$1" | fold -s -w "$cols"; }
note() { echo "$1" | fold -s -w $((cols > 20 ? cols - 3 : 17)) | sed 's/^/   /'; }
title() { # <patch>: short on a narrow screen, else the name of the folder
  if [ "$cols" -lt 56 ]; then echo "$LIST" | awk -v n="$1" '$1 == n { sub(/^[^ ]+ [^ ]+ [^ ]+ [^ ]+ /, ""); print }'; else echo "$1"; fi
}
rule() { # <left> <middle> <right> <widths of the columns>
  l=$1 mid=$2 end=$3; shift 3
  for w in "$@"; do
    printf '%s' "$l"; l=$mid
    while [ "$w" -gt 0 ]; do printf '%s' "$H"; w=$((w - 1)); done
  done
  echo "$end"
}
table() {
  width
  if [ ! -t 1 ]; then
    awk -F'|' '{ printf "%2d  %-35s  %-8s  %s\n", NR, $1, $5, $6 }' "$W/list"
    return
  fi
  if [ "$cols" -lt 56 ]; then t=18; else t=35; fi
  has=$(awk -F'|' '$3 == "phosh" && ($5 == "ok" || $5 == "renew" || $5 == "repair") { print NR; exit }' "$W/list")
  i=0
  rule $TOP 4 $((t + 2)) 10
  printf "$V $B%2s$N $V $B%-${t}s$N $V $B%-8s$N $V\n" No Patch State
  rule $MID 4 $((t + 2)) 10
  while IFS='|' read -r n kind group needs st text; do
    i=$((i + 1)) c=''
    case $st in
      ok)
        v=$(echo "$text" | sed -n 's/^installed, \(v[^, ]*\).*/\1/p'); c=$G m="ok $v"
        case $needs.$text in phone.*'after a restart'*) c=$Y m=reboot ;; esac ;;
      renew|repair) c=$Y m=update ;;
      missing) if [ $kind = opt ]; then m=option; else m=new; fi ;;
      held) case $has.$n in 3.*|2.phosh-rotation-fixes) m="in $has" ;; *) m=option ;; esac ;;
      *) c=$E m='!' ;;
    esac
    printf "$V %2d $V %-${t}s $V $c%-8s$N $V\n" $i "$(title "$n")" "$m"
  done < "$W/list"
  rule $END 4 $((t + 2)) 10
  awk -F'|' '$5 == "unfit" || $5 == "wait" { print NR "|" $6 }' "$W/list" | while IFS='|' read -r i text; do
    echo "$text" | fold -s -w $((cols - 4)) | sed "1s/^/$E$(printf '%2d' "$i")$N: /; 1!s/^/    /"
  done
}
choice() { printf "$V $B%-3s$N $V %-$((t + 10))s $V\n" "$1" "$2"; } # <input> <what it does>
field() { awk -F'|' -v n="$1" -v f="$2" '$1 == n { print $f }' "$W/list"; }
to_renew() { awk -F'|' '$5 == "renew" || $5 == "repair" || ($5 == "wait" && $6 ~ /^Installed/) { print $1 }' "$W/list"; }
to_add() { awk -F'|' '$2 == "yes" && ($5 == "missing" || ($5 == "wait" && $6 !~ /^Installed/)) { print $1 }' "$W/list"; }

reboot='' failed='' done=''
install() { # <patches>
  width; echo "${B}Installing ...$N"
  for n in "$@"; do
    state=$(field "$n" 5)
    if [ "$state" = ok ]; then echo "= $(title "$n")"; note "is up to date"; continue; fi
    right=$(grep -c '^  /.*: patched$' "$W/$n.status")
    files=$(grep -c '^  /' "$W/$n.status")
    if [ "$state" = repair ]; then run "$n" undo --force || :; fi
    if run "$n" install; then
      echo "+ $(title "$n")"
      done=yes
      # Only written down, the files were right already: no restart
      if [ "$right" != "$files" ] || [ "$files" = 0 ]; then
        if [ "$(field "$n" 4)" = phone ]; then reboot=yes; fi
      fi
      if [ "$n" = android-rotation ]; then note "Next: hold the phone upright and switch Android on in Settings."; fi
      if [ "$n" = weather-landscape ]; then note "If Weather is open: close it and open it again."; fi
    else
      echo "! $(title "$n")"
      note "NOT installed. $(reason "$W/$n.install")"
      failed=yes
    fi
  done
}
undo() { # <patches>
  width; echo "${B}Removing ...$N"
  for n in "$@"; do
    if run "$n" undo; then
      if grep -q '^Undone' "$W/$n.undo"; then
        echo "- $(title "$n")"
        done=yes
        if [ "$(field "$n" 4)" = phone ]; then reboot=yes; fi
      else echo "= $(title "$n")"; note "was not installed"; fi
    else
      echo "! $(title "$n")"
      note "NOT removed. $(reason "$W/$n.undo")"
      failed=yes
    fi
  done
}
check() { echo "Checking the patches ..."; scan; }
show() { check; table; }
finish() {
  if [ -n "$reboot" ] && [ -n "$ROOT" ]; then say "The change takes effect with the next start of that system."
  elif [ -n "$reboot" ]; then
    say "Restart the phone once for the changes. It closes all apps, stops Android and ends a call."
    if [ -n "$ASK" ] && [ -t 0 ]; then
      printf 'Restart now? [y/N] '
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
  old=$(to_renew) new=$(to_add)
  need=$(echo $old $new)
  rule $TOP 5 $((t + 12))
  if [ -n "$old" ] && [ -n "$new" ]; then
    choice a "install and update all ($(echo $need | wc -w))"
    choice u "only update ($(echo $old | wc -w))"
  elif [ -n "$old" ]; then choice a "update all ($(echo $old | wc -w))"
  elif [ -n "$new" ]; then choice a "install all ($(echo $new | wc -w))"; fi
  choice 3 'only number 3 (or: 3 5)'
  choice 'r 3' 'remove number 3'
  choice c 'check again'
  choice q quit
  rule $END 5 $((t + 12))
  printf 'Choice: '
  read -r line || line=q
  set -f; set -- $line; set +f
  [ $# -gt 0 ] || continue
  echo
  # The state may have changed since the table was shown, for example Android was switched off
  case $1 in
    q|Q) break ;;
    c|C) show; continue ;;
    a|A|all|All|u|U)
      check
      need=$(to_renew)
      case $1 in u|U) ;; *) need="$need $(to_add)" ;; esac
      if [ -n "$(echo $need)" ]; then install $need; else echo "Nothing to do."; table; continue; fi ;;
    r|R)
      shift
      if [ $# -gt 0 ] && what=$(pick "$@"); then undo $what; else echo "Which number? Like: r 5"; continue; fi ;;
    *) if what=$(pick "$@"); then install $what; else echo "Not understood: $line"; continue; fi ;;
  esac
  echo; show
done
finish
