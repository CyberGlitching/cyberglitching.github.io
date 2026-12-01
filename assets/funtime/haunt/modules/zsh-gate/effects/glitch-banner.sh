#!/usr/bin/env zsh
emulate -L zsh
base="T H E   B O X"
glitch=(T̷ H̴ E̶ B̵ O̸ X̷ "#" "%" "@" "░" "▒" "▓")
for f in {1..5}; do
    line=""
    for (( i=1;i<=${#base};i++ )); do
        (( RANDOM%3==0 )) && line+=${glitch[$((RANDOM%${#glitch}+1))]} || line+=${base[$i]}
    done
    print -P "\r%F{red}$line%f"
    sleep 0.15
done
print -P "%F{red}%B$base%b%f  %F{242}is watching.%f"
exit 0
