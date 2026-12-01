#!/usr/bin/env zsh
# Beneficial: records an "achievement" and shows your haunt stats.
emulate -L zsh
log="$HOME/.haunt_achievements"
fires=$(wc -l < /tmp/haunt-fired.log 2>/dev/null | tr -d ' '); fires=${fires:-?}
flags=$(grep -c 'flag{' "$HOME/ctfFlag.txt" 2>/dev/null); flags=${flags:-0}
ts=$(date '+%F %T')
print -r -- "$ts  survived an encounter (total fires seen: $fires)" >> "$log" 2>/dev/null
print -P "%F{cyan}🏆 ACHIEVEMENT:%f you endured the box."
print -P "   encounters logged: %F{yellow}$fires%f   flags earned: %F{yellow}$flags%f"
print -P "   %F{242}history: $log%f"
exit 0
