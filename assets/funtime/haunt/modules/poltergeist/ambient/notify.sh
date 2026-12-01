#!/usr/bin/env bash
phrases=(
 "ALWAYS WATCHES. NO EYES." "it followed you home"
 "don't turn around" "you left a door open" "it remembers you"
 "check behind you" "something is in the other room" "it knows your password"
 "you are not alone in this session" "STILL HERE"
)
msg="${phrases[$((RANDOM % ${#phrases[@]}))]}"
command -v notify-send >/dev/null || exit 0
notify-send -u critical -t 8000 "⚠" "$msg" 2>/dev/null
exit 0
