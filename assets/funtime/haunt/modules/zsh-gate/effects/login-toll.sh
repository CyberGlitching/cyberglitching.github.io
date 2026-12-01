#!/usr/bin/env zsh
emulate -L zsh
words=(please thanks mercy tribute respect)
w=${words[$((RANDOM%${#words}+1))]}
print -P "%F{yellow}The box demands tribute. Type the word: %B$w%b%f"
print -n "  > "; read -r ans </dev/tty
if [[ ${ans:l} == $w ]]; then print -P "%F{green}The box accepts your tribute.%f"
else print -P "%F{magenta}Close enough. The box is lenient today.%f"; fi
exit 0
