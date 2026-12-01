#!/usr/bin/env zsh
emulate -L zsh
typeset -U bases

phrases=(
 "ALWAYS WATCHES" "NO EYES" "DON'T LOOK" "IT FOLLOWS" "CAN'T RUN"
 "BEHIND YOU" "LEAVE NOW" "HELP ME" "DON'T RUN IT SEES" "NO NO NO NO"
 "STILL HERE" "YOU LEFT A DOOR OPEN" "IT REMEMBERS YOU" "GO BACK"
)
msg=${phrases[$((RANDOM%${#phrases}+1))]}

command -v xfconf-query >/dev/null || { print -P "%F{red}$msg%f"; exit 0; }

img=/tmp/haunt_slender.png
ok=0
gen=""
command -v convert >/dev/null && gen=convert
[[ -z $gen ]] && command -v magick >/dev/null && gen=magick
if [[ -n $gen ]]; then
    $gen -size 2560x1440 xc:black -fill '#d0d0d0' -gravity center \
        -pointsize $((RANDOM%50+120)) -annotate 0 "$msg" "$img" 2>/dev/null && [[ -s $img ]] && ok=1
fi
print -u2 "[haunt] gen=${gen:-none} image_ok=$ok"

for p in ${(f)"$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/image-style$')"}; do
    bases+=${p%/image-style}
done
for c in ${(f)"$(xrandr 2>/dev/null | awk '/ connected/{print $1}')"}; do
    bases+="/backdrop/screen0/monitor$c"
    bases+="/backdrop/screen0/monitor$c/workspace0"
done
for n in 0 1 2 3 4; do
    bases+="/backdrop/screen0/monitor$n"
    bases+="/backdrop/screen0/monitor$n/workspace0"
done
print -u2 "[haunt] candidate_bases=${#bases}"

setp() { xfconf-query -c xfce4-desktop -p "$1" -s "$3" 2>/dev/null || xfconf-query -c xfce4-desktop -p "$1" -n -t "$2" -s "$3" 2>/dev/null; }

orig_file="$HOME/.haunt_wallpaper_orig"
if [[ ! -f $orig_file ]]; then
    for b in $bases; do
        cur=$(xfconf-query -c xfce4-desktop -p "$b/last-image" 2>/dev/null)
        [[ -n $cur ]] && { print -r -- "$cur" > "$orig_file"; break; }
    done
fi

if (( ok )); then
    for b in $bases; do
        setp "$b/last-image" string "$img"
        setp "$b/last-single-image" string "$img"
        setp "$b/image-path" string "$img"
        setp "$b/image-style" int 5
        setp "$b/image-show" bool true
    done
fi
xfdesktop --reload 2>/dev/null

print -P "%F{red}$msg%f"
exit 0
