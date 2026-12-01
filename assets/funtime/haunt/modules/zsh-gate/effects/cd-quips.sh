#!/usr/bin/env zsh
emulate -L zsh
quips=(
 "you walk into a new directory. it smells of old sockets."
 "a cold draft. something was deleted here once."
 "the files watch you pass. none speak."
 "you sense a flag nearby. (you're probably wrong.)"
 "footprints in the inode dust. yours? maybe."
)
print -P "%F{242}$PWD: ${quips[$((RANDOM%${#quips}+1))]}%f"
exit 0
