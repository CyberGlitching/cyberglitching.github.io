#!/usr/bin/env zsh
emulate -L zsh
if command -v cmatrix >/dev/null; then
    timeout 2 cmatrix -b -u 3 2>/dev/null
else
    cols=$(tput cols 2>/dev/null || echo 80)
    chars=(0 1 ァ イ ウ ェ カ キ ク 7 3 9 x z)
    for row in {1..12}; do
        line=""
        for (( c=0; c<cols; c++ )); do
            (( RANDOM % 4 == 0 )) && line+=${chars[$((RANDOM%${#chars}+1))]} || line+=" "
        done
        print -P "%F{green}$line%f"
        sleep 0.08
    done
fi
exit 0
