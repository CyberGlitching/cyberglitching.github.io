#!/usr/bin/env zsh
emulate -L zsh
h=$(date +%H)
if (( 10#$h >= 0 && 10#$h < 5 )); then
    print -P "%F{magenta}It is %B$(date '+%H:%M')%b. The box is most awake now. Why are you?%f"
else
    print -P "%F{magenta}The box dreams of midnight. It is only $(date '+%H:%M'), though.%f"
fi
exit 0
