#!/usr/bin/env zsh
# Press ENTER fast when "GO" appears. Under 600ms passes. exit 0/1.
emulate -L zsh
zmodload zsh/datetime 2>/dev/null
print -P "%F{cyan}Reaction test.%f Hit ENTER the instant you see GO (don't jump early)."
sleep $(( (RANDOM % 25 + 15) / 10.0 ))   # 1.5-4.0s
print -n "GO! "
start=$EPOCHREALTIME
read -r _ </dev/tty || exit 1
ms=$(( (EPOCHREALTIME - start) * 1000 ))
printf "  %.0f ms\n" $ms
if (( ms < 600 )); then print -P "%F{green}Quick. Pass.%f"; exit 0
else print -P "%F{red}Too slow. The box wins.%f"; exit 1; fi
