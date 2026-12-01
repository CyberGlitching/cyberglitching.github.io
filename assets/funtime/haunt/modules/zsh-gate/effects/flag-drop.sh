#!/usr/bin/env zsh
# Beneficial: hides a real flag file somewhere under $HOME for you to find.
emulate -L zsh
tok=$(tr -dc 'a-z0-9' </dev/urandom | head -c 8)
dirs=("$HOME" "$HOME/.cache" "$HOME/.local/share" "$HOME/Documents")
d=${dirs[$((RANDOM%${#dirs}+1))]}
mkdir -p "$d" 2>/dev/null
names=(.box_treasure flag .hidden_prize reward.box)
f="$d/${names[$((RANDOM%${#names}+1))]}_${tok}.txt"
print -r -- "flag{the_box_rewards_the_curious_$tok}" > "$f" 2>/dev/null && {
    print -P "%F{green}The box hid a flag somewhere under your home. Go find it:%f"
    print -P "   %F{242}hint: try  grep -rl 'flag{' ~ 2>/dev/null%f"
} || print -P "%F{242}the box meant to leave a gift but couldn't.%f"
exit 0
