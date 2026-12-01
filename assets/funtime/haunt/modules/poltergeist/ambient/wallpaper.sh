#!/usr/bin/env bash
phrases=(
 "ALWAYS WATCHES" "NO EYES" "DON'T LOOK" "IT FOLLOWS" "CAN'T RUN"
 "BEHIND YOU" "LEAVE NOW" "HELP ME" "DON'T RUN IT SEES" "NO NO NO NO"
 "STILL HERE" "YOU LEFT A DOOR OPEN" "IT REMEMBERS YOU" "GO BACK"
)
msg="${phrases[$((RANDOM % ${#phrases[@]}))]}"

command -v xfconf-query >/dev/null || exit 0

img=/tmp/haunt_slender.png
ok=0
gen=""
command -v convert >/dev/null && gen=convert
[[ -z "$gen" ]] && command -v magick >/dev/null && gen=magick
if [[ -n "$gen" ]]; then
    "$gen" -size 2560x1440 xc:black -fill '#d0d0d0' -gravity center \
        -pointsize $((RANDOM % 50 + 120)) -annotate 0 "$msg" "$img" 2>/dev/null \
        && [[ -s "$img" ]] && ok=1
fi

declare -A seen; bases=()
add() { [[ -z "${seen[$1]:-}" ]] && { bases+=("$1"); seen[$1]=1; }; }
while IFS= read -r p; do add "${p%/image-style}"; done < <(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/image-style$')
while IFS= read -r c; do add "/backdrop/screen0/monitor$c"; add "/backdrop/screen0/monitor$c/workspace0"; done < <(xrandr 2>/dev/null | awk '/ connected/{print $1}')
for n in 0 1 2 3 4; do add "/backdrop/screen0/monitor$n"; add "/backdrop/screen0/monitor$n/workspace0"; done

setp() { xfconf-query -c xfce4-desktop -p "$1" -s "$3" 2>/dev/null || xfconf-query -c xfce4-desktop -p "$1" -n -t "$2" -s "$3" 2>/dev/null; }

orig="$HOME/.haunt_wallpaper_orig"
if [[ ! -f "$orig" ]]; then
    for b in "${bases[@]}"; do
        cur="$(xfconf-query -c xfce4-desktop -p "$b/last-image" 2>/dev/null)"
        [[ -n "$cur" ]] && { printf '%s\n' "$cur" > "$orig"; break; }
    done
fi

if (( ok )); then
    for b in "${bases[@]}"; do
        setp "$b/last-image" string "$img"
        setp "$b/last-single-image" string "$img"
        setp "$b/image-path" string "$img"
        setp "$b/image-style" int 5
        setp "$b/image-show" bool true
    done
fi
xfdesktop --reload 2>/dev/null
exit 0
