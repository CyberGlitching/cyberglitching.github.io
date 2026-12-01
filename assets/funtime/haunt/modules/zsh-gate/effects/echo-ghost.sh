#!/usr/bin/env zsh
emulate -L zsh
last=$(fc -ln -1 2>/dev/null | sed 's/^ *//')
[[ -z $last ]] && last="whatever you just did"
quips=("...really?" "bold choice." "the box judges you." "typed with such confidence." "we both know that wont work.")
print -P "%F{242}ghost echoes:%f \"$last\" ${quips[$((RANDOM%${#quips}+1))]}"
exit 0
