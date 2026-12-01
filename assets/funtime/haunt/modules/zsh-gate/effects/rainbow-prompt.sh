#!/usr/bin/env zsh
emulate -L zsh
txt="the box paints your terminal"
colors=(1 3 2 6 4 5)
out=""
i=1
for (( c=1; c<=${#txt}; c++ )); do
    ch=${txt[$c]}
    col=${colors[$(( (i-1) % ${#colors} + 1 ))]}
    out+="%F{$col}$ch%f"
    (( i++ ))
done
print -P "$out"
exit 0
