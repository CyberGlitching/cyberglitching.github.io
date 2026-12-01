#!/usr/bin/env zsh
emulate -L zsh
hints=(
 "flags favor those who read /tmp/haunt-fired.log"
 "the box keeps its secrets in dotfiles"
 "ctfFlag.txt grows each time you beat a game"
 "grep is the key that opens the home directory"
 "250 and 400 are the numbers of your fate"
)
print -P "%F{magenta}oracle hint:%f ${hints[$((RANDOM%${#hints}+1))]}"
exit 0
