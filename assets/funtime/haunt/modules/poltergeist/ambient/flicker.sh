#!/usr/bin/env bash
command -v xfconf-query >/dev/null || exit 0
props="$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/last-image$')"
[[ -z "$props" ]] && exit 0

orig="$HOME/.haunt_wallpaper_orig"
if [[ ! -f "$orig" ]]; then
    first="$(head -1 <<< "$props")"
    cur="$(xfconf-query -c xfce4-desktop -p "$first" 2>/dev/null)"
    [[ -n "$cur" ]] && printf '%s\n' "$cur" > "$orig"
fi

black=/tmp/haunt_black.png
command -v convert >/dev/null && convert -size 1920x1080 xc:black "$black" 2>/dev/null
[[ -f "$black" ]] || exit 0

for i in 1 2 3; do
    while IFS= read -r p; do
        [[ -z "$p" ]] && continue
        xfconf-query -c xfce4-desktop -p "$p" -s "$black" 2>/dev/null
    done <<< "$props"
    xfdesktop --reload 2>/dev/null
    sleep 0.25
    if [[ -f "$orig" ]]; then
        saved="$(cat "$orig")"
        while IFS= read -r p; do
            [[ -z "$p" ]] && continue
            xfconf-query -c xfce4-desktop -p "$p" -s "$saved" 2>/dev/null
        done <<< "$props"
        xfdesktop --reload 2>/dev/null
    fi
    sleep 0.25
done
exit 0
