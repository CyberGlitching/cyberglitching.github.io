#!/usr/bin/env zsh
emulate -L zsh
cond=("100% chance of segfaults" "scattered kernel panics" "heavy packet loss, visibility nil" "cold front of denied permissions" "dense fog of race conditions")
t=$((RANDOM%40-5))
print -P "%F{cyan}  .-.    %fBox Forecast"
print -P "%F{cyan} (   ).  %f${cond[$((RANDOM%${#cond}+1))]}"
print -P "%F{cyan}(___(__) %ftemp: ${t}°C   wind: /dev/null"
exit 0
