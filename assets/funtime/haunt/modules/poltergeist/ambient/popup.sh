#!/usr/bin/env bash
phrases=(
 "I can see you." "Why are you still here?" "You shouldn't have run that."
 "There is no flag. There was never a flag." "Look behind you."
 "The box is awake now." "You have 8 pages left to find."
)
msg="${phrases[$((RANDOM % ${#phrases[@]}))]}"
if command -v zenity >/dev/null; then
    ( zenity --warning --title="" --text="$msg" --timeout=6 2>/dev/null ) &
elif command -v xmessage >/dev/null; then
    ( xmessage -center -timeout 6 "$msg" 2>/dev/null ) &
fi
exit 0
