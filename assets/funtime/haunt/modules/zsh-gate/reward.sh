#!/usr/bin/env zsh
# Drop a CTF flag as the reward for beating the box. Called by the gate on a win.
emulate -L zsh
src=${1:-haunt}
tok=$(tr -dc 'a-z0-9' </dev/urandom | head -c 8)
flag="flag{box_bested_via_${src}_${tok}}"
out="$HOME/ctfFlag.txt"
print -r -- "$flag" >> "$out" 2>/dev/null || out="/tmp/ctfFlag.txt"
[[ $out == /tmp/* ]] && print -r -- "$flag" >> "$out" 2>/dev/null
print -P "%F{green}The box yields a prize:%f %B$out%b"
print -P "   -> %F{yellow}$flag%f"
