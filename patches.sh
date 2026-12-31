#!/bin/sh
# All patches of this folder in one place.
# sh patches.sh                     a menu: shows the state of every entry, installs, renews or removes the chosen ones
# sh patches.sh status [<names>]    only shows the state, changes nothing
# sh patches.sh install --all       installs what is missing and renews what is older, damaged or incomplete, leaves the rest alone
# sh patches.sh install --update    renews only what is already installed
# sh patches.sh install <names>     only these folders, also optional ones
# sh patches.sh undo <names>        puts the original files of these folders back
# --no-prompt asks nothing. ROOT=<folder> works on a mounted FuriOS file system instead of the running one.
# An entry of the menu can consist of several folders. Every folder keeps its own patch.sh with check, install, status and undo, this script only calls them.
set -u
case ${BOX:-${LC_ALL:-${LC_CTYPE:-${LANG:-}}}} in *UTF-8*|*utf8*|yes) BOX=yes ;; *) BOX=no ;; esac     # lines for the table
export LC_ALL=C
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=${ROOT:-}

# States: ok, renew, repair (damaged: original back, then installed again), missing, held (another folder of its entry contains it),
# wait (Android has to be off first, is tried every time), unfit
# The entries of the menu, titles up to 18 characters. Below each one its folders: kind, restart (phone or no), folder
# part: belongs to the entry; add: option, only on purpose; alt: option that contains the part of its entry and replaces it;
# old: no longer offered, the part of its entry contains it and replaces it
LIST='
1 Screen rotation
  part phone phoc-rotation-fixes
2 App switcher
  part phone phosh-switcher-cards
  old phone phosh-rotation-fixes
2b Higher home bar
  alt phone phosh-home-bar-landscape
3 Android rotation
  part phone andromeda-composer-watchdog
  part no android-rotation
4 Android autostart
  part no android-autostart-wait-for-keyboard
5 Split keyboard
  part no keyboard-lower-split
6 Mobile signal
  part phone ofono2mm-signal-icon
  part phone signal-strength-scale
6b Band 71
  add phone ofono2mm-band-71
7 Wi-Fi
  part phone wifi-dhcp-broadcast
  part no wifi-first-with-vpn
8 Small wallpapers
  part no lean-wallpapers
9 Weather landscape
  part no weather-landscape
10 Firefox tabs
  part no firefox-landscape-tabs
'

usage() { sed -n '3,9p' "$0" | sed 's/^# //'; exit 2; }
rows() { echo "$LIST" | awk -v OFS='|' '$1 ~ /^[0-9]/ { no = $1; sub(/^[^ ]+ /, ""); title = $0; next } NF { print no, $1, $2, $3, title }'; }     # number, kind, restart, folder, title
names() { rows | cut -d'|' -f4; }
numbers() { rows | cut -d'|' -f1 | uniq; }
title() { rows | awk -F'|' -v no="$1" '$1 == no { print $5; exit }'; }     # <number>
folders() { rows | awk -F'|' -v no="$1" -v kind="$2" '$1 == no && $2 ~ kind { print $4 }'; }     # <number> <kinds>

CMD='' WHICH='' ASK=yes
for a in "$@"; do
  case $a in
    status|install|undo) [ -z "$CMD" ] || usage; CMD=$a ;;
    --all) WHICH=all ;;
    --update) WHICH=update ;;
    --no-prompt) ASK='' ;;
    *) names | grep -qxF -- "$a" || { echo "There is no patch $a here." >&2; usage; }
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

scan() { # all folders to $W/list: number, kind, restart, folder, state, text
  : > "$W/list"
  rows | while IFS='|' read -r no kind needs n title; do
    look "$n"
    printf '%s|%s|%s|%s|%s|%s\n' "$no" "$kind" "$needs" "$n" "$st" "$text" >> "$W/list"
  done
  # Where one folder contains another, only one of them is there: the others are out of the question, an old one is renewed by its successor
  awk -F'|' -v OFS='|' '
    { e = $1 + 0 }
    NR == FNR {
      if ($2 == "alt" || $2 == "old") one[e] = 1
      if (!(e in has) && ($5 == "ok" || $5 == "renew" || $5 == "repair")) { has[e] = $4; kind[e] = $2; state[e] = $5 }
      next
    }
    (e in one) && (e in has) && $4 != has[e] {
      if ($2 == "part" && kind[e] == "old") { $5 = state[e] == "repair" ? "repair" : "renew"; $6 = has[e] " is installed. " $4 " contains it and replaces it." }
      else { $5 = "held"; $6 = "not needed, " has[e] " is installed" }
    }
    { print }' "$W/list" "$W/list" > "$W/list.new"
  mv "$W/list.new" "$W/list"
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
rule() { # <left> <middle> <right> <widths of the columns>
  l=$1 mid=$2 end=$3; shift 3
  for w in "$@"; do
    printf '%s' "$l"; l=$mid
    while [ "$w" -gt 0 ]; do printf '%s' "$H"; w=$((w - 1)); done
  done
  echo "$end"
}
count() { # the state of every entry, from its folders. $W/rows: number, state, colour; $W/notes: number, text
  : > "$W/notes"
  awk -F'|' -v OFS='|' -v notes="$W/notes" '
    function tell(a, b) { if (!((a + 0, b) in told)) { told[a + 0, b] = 1; print a, b > notes } }
    { no[NR] = $1; kind[NR] = $2; needs[NR] = $3; name[NR] = $4; st[NR] = $5; text[NR] = $6; if ($2 == "alt") alt[$1 + 0] = NR; if ($2 == "part") parts[$1]++ }
    END {
      for (i = 1; i <= NR; i = last + 1) {
        for (last = i; no[last + 1] == no[i]; ) last++
        all = here = old = stuck = can = boot = 0
        for (j = i; j <= last; j++) if (kind[j] != "old") {
          k = kind[j] == "part" && st[j] == "held" ? alt[no[j] + 0] : j
          all++
          if (st[k] == "renew" || st[k] == "repair") old++
          if (text[k] ~ /^Installed/) stuck++
          if (st[k] == "ok" || st[k] == "renew" || st[k] == "repair" || text[k] ~ /^Installed/) here++
          if (st[k] == "missing" || st[k] == "held") can++
          if (st[k] == "ok" && needs[k] == "phone" && text[k] ~ /after a restart/) { boot++; late[j] = 1 }
          if (st[j] == "wait" || st[j] == "unfit") tell(no[j], (parts[no[j]] > 1 ? name[j] ": " : "") text[j])
          if (text[j] ~ /replaces it/) tell(no[j], text[j])
        }
        if (old) print no[i], "update", "Y"
        else if (stuck) print no[i], "!", "E"
        else if (here == all) print no[i], boot ? "reboot" : "ok", boot ? "Y" : "G"
        else if (here) print no[i], here " of " all, "Y"
        else if (can) print no[i], kind[i] == "part" ? "new" : "option", ""
        else print no[i], "!", "E"
        if (here && here < all) for (j = i; j <= last; j++) {
          if (st[j] == "missing") tell(no[i], "missing: " name[j])
          if (late[j]) tell(no[i], name[j] ": active after a restart")
        }
      }
    }' "$W/list" > "$W/rows"
}
table() {
  width
  count
  if [ ! -t 1 ]; then
    while IFS='|' read -r no m c; do
      printf '%-2s  %-18s  %s\n' "$no" "$(title "$no")" "$m"
      details "$no"
    done < "$W/rows"
    return
  fi
  rule $TOP 4 20 10
  printf "$V $B%-2s$N $V $B%-18s$N $V $B%-8s$N $V\n" No Patch State
  rule $MID 4 20 10
  while IFS='|' read -r no m c; do
    case $c in G) c=$G ;; Y) c=$Y ;; E) c=$E ;; esac
    printf "$V %-2s $V %-18s $V $c%-8s$N $V\n" "$no" "$(title "$no")" "$m"
  done < "$W/rows"
  rule $END 4 20 10
  while IFS='|' read -r no text; do
    echo "$text" | fold -s -w $((cols > 24 ? cols - 4 : 20)) | sed "1s/^/$E$(printf '%-3s' "$no:")$N /; 1!s/^/    /"
  done < "$W/notes"
}
details() { awk -F'|' -v a="$1" '$1 == a || $4 == a { printf "      %-35s  %-7s  %s\n", $4, $5, $6 }' "$W/list"; } # <number or folder>
choice() { printf "$V $B%-3s$N $V %-28s $V\n" "$1" "$2"; } # <input> <what it does>
field() { awk -F'|' -v n="$1" -v f="$2" '$4 == n { print $f }' "$W/list"; }
to_renew() { awk -F'|' '$2 != "old" && ($5 == "renew" || $5 == "repair" || ($5 == "wait" && $6 ~ /^Installed/)) { print $4 }' "$W/list"; }
to_add() { awk -F'|' '$2 == "part" && ($5 == "missing" || ($5 == "wait" && $6 !~ /^Installed/)) { print $4 }' "$W/list"; }
entries() { # <folders>: how many entries of the menu they belong to
  for n in "$@"; do field "$n" 1; done | tr -d 'a-z' | sort -u | wc -l
}

reboot='' failed='' done=''
put_in() { # <folder>: installs it. A damaged file goes back to the original first, also if another folder of its entry left it
  for m in $(awk -F'|' -v n="$1" '
    NR == FNR { if ($4 == n) e = $1 + 0; if ($2 == "alt") one[$1 + 0] = 1; next }
    $5 == "repair" && ($4 == n || ($1 + 0 == e && (e in one))) { print $4 }' "$W/list" "$W/list"); do run "$m" undo --force || :; done
  run "$1" install
}
there() { # <folder>: false if nothing of it can be on this system
  [ ! -d "$ROOT/var/lib/furios-patches/$1" ] || return 0
  case $(field "$1" 5).$(field "$1" 6) in missing.*|*.'folder is missing here') return 1 ;; ok.*|renew.*|repair.*|held.*|*.Installed*|*.replaced*) return 0 ;; *) return 1 ;; esac
}
result() { # <sign and title> <number> <folders that worked>: names the folders if it was not the whole entry
  echo "$1"
  if [ "$(echo $3)" != "$(echo $(folders "$2" 'part|add|alt'))" ]; then for m in $3; do note "$m"; done; fi
}
install() { # <folders>
  width; echo "${B}Installing ...$N"
  for no in $(numbers); do
    good='' same='' bad='' next=''; : > "$W/why"
    for n in $(folders "$no" .); do
      case " $* " in *" $n "*) ;; *) continue ;; esac
      if [ "$(field "$n" 5)" = ok ]; then same="$same $n"; continue; fi
      right=$(grep -c '^  /.*: patched$' "$W/$n.status")
      files=$(grep -c '^  /' "$W/$n.status")
      if put_in "$n"; then
        good="$good $n" done=yes
        # Only written down, the files were right already: no restart
        if [ "$right" != "$files" ] || [ "$files" = 0 ]; then
          if [ "$(field "$n" 3)" = phone ]; then reboot=yes; fi
        fi
        if [ "$n" = android-rotation ]; then
          if [ -n "$reboot" ]; then next="Next: restart the phone, then hold it upright and switch Android on in Settings."
          else next="Next: hold the phone upright and switch Android on in Settings."; fi
        fi
        if [ "$n" = ofono2mm-band-71 ]; then next="After the restart, switch the band on: sh patch.sh enable, in the folder $n."; fi
        if [ "$n" = weather-landscape ]; then next="If Weather is open: close it and open it again."; fi
        if [ "$n" = firefox-landscape-tabs ]; then next="If Firefox is open: close it and open it again."; fi
      else
        bad="$bad $n" failed=yes
        echo "NOT installed: $n. $(reason "$W/$n.install")" >> "$W/why"
      fi
    done
    if [ -n "$bad" ]; then
      echo "! $(title "$no")"
      if [ -n "$good" ]; then note "Installed:$good"; fi
      while read -r line; do note "$line"; done < "$W/why"
    elif [ -n "$good" ]; then result "+ $(title "$no")" "$no" "$good"
    elif [ -n "$same" ]; then result "= $(title "$no")" "$no" "$same"; note "is up to date"; fi
    if [ -n "$next" ]; then note "$next"; fi
  done
}
undo() { # <folders>
  width; echo "${B}Removing ...$N"
  for no in $(numbers); do
    good='' same='' bad='' name=$(title "$no"); : > "$W/why"
    if [ -n "$(folders "$no" alt)" ]; then name="$(title "${no%[a-z]}"), $name"; fi      # it contains that entry, both go
    for n in $(folders "$no" .); do
      case " $* " in *" $n "*) ;; *) continue ;; esac
      if [ "$(field "$n" 5)" = held ]; then
        for m in "$@"; do if [ "$(field "$n" 6)" = "not needed, $m is installed" ]; then continue 2; fi; done
      fi
      if ! there "$n"; then same="$same $n"
      elif run "$n" undo; then
        if grep -q '^Undone' "$W/$n.undo" || { [ "$n" = lean-wallpapers ] && [ "$(field "$n" 5)" != missing ]; }; then
          good="$good $n" done=yes
          if [ "$(field "$n" 3)" = phone ]; then reboot=yes; fi
        else same="$same $n"; fi
      else
        why=$(reason "$W/$n.undo")
        if [ "$why" = 'not installed.' ]; then same="$same $n"; continue; fi
        bad="$bad $n" failed=yes
        echo "NOT removed: $n. $why" >> "$W/why"
      fi
    done
    if [ -n "$bad" ]; then
      echo "! $name"
      if [ -n "$good" ]; then note "Removed:$good"; fi
      while read -r line; do note "$line"; done < "$W/why"
    elif [ -n "$good" ]; then result "- $name" "$no" "$good"
    elif [ -n "$same" ]; then echo "= $name"; note "was not installed"; fi
  done
}
swap() { # <number>: removes an option that contains the part of its entry. The part comes back in its place
  a=$(folders "$1" alt) b=$(folders "${1%[a-z]}" part)
  width; echo "${B}Removing ...$N"
  case $(field "$a" 5) in ok|renew|repair) ;; *) echo "= $(title "$1")"; note "was not installed"; return ;; esac
  if put_in "$b"; then
    echo "- $(title "$1")"
    note "$(title "${1%[a-z]}") stays, with $b"
    done=yes
    if [ "$(field "$b" 3)" = phone ]; then reboot=yes; fi
  else
    echo "! $(title "$1")"
    note "NOT removed. $(reason "$W/$b.install")"
    failed=yes
  fi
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
pick() { # <install|undo> <numbers or names>: the folders, or nothing if one of them is wrong
  what=$1; shift
  for a in "$@"; do
    if names | grep -xF -- "$a"; then continue; fi
    numbers | grep -qxF -- "$a" || return 1
    # Installing: the parts of the entry, or the option that is there in their place. Removing: all that belongs to the entry
    awk -F'|' -v a="$a" -v what="$what" '
      what == "undo" { if ($1 == a || $1 + 0 == a) print $4; next }
      $1 + 0 == a && $2 == "alt" && ($5 == "ok" || $5 == "renew" || $5 == "repair") { alt = $4 }
      $1 == a && $2 != "old" { part = part $4 "\n" }
      END { if (what != "undo") printf "%s", alt ? alt "\n" : part }' "$W/list"
  done
}

case $CMD in
status)
  case $WHICH in ''|all|update) show ;; *) scan; for n in $WHICH; do details "$n"; done ;; esac
  exit 0 ;;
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
  if [ -z "$need" ]; then
    if awk -F'|' '$5 == "unfit" && ($2 == "part" || $6 ~ /^Installed/) { f = 1 } END { exit !f }' "$W/list"; then echo "Nothing else is possible now."
    else echo "All is up to date."; fi
  fi
  rule $TOP 5 30
  # u and a always mean the same, and are shown when there is something to do for them
  if [ -n "$old" ]; then choice u "update ($(entries $old))"; fi
  if [ -n "$new" ] && [ -n "$old" ]; then choice a "install and update all ($(entries $need))"
  elif [ -n "$new" ]; then choice a "install what is missing ($(entries $new))"; fi
  choice 3 'only number 3 (or: 3 5)'
  choice 2b 'an option, not part of "a"'
  choice 'r 3' 'remove number 3'
  choice c 'check again'
  choice q quit
  rule $END 5 30
  printf 'Choice: '
  read -r line || line=q
  set -f; set -- $(echo "$line" | tr 'A-Z' 'a-z'); set +f
  [ $# -gt 0 ] || continue
  echo
  # The state may have changed since the table was shown, for example Android was switched off
  case $1 in
    q) break ;;
    c) show; continue ;;
    a|all|u)
      check
      need=$(to_renew)
      case $1 in u) ;; *) need="$need $(to_add)" ;; esac
      if [ -n "$(echo $need)" ]; then install $need; else echo "Nothing to do."; table; continue; fi ;;
    r)
      shift
      if [ $# = 0 ] || ! pick undo "$@" > /dev/null; then echo "Which number? Like: r 5"; continue; fi
      rest=''
      for a in "$@"; do if [ -n "$(folders "$a" alt)" ]; then swap "$a"; else rest="$rest $a"; fi; done
      if [ -n "$rest" ]; then undo $(pick undo $rest); fi ;;
    *) if what=$(pick install "$@"); then install $what; else echo "Not understood: $line"; continue; fi ;;
  esac
  echo; show
done
finish
