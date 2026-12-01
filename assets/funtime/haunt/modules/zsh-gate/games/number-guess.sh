#!/usr/bin/env zsh
# Guess the box's number 1-100 within 7 tries. exit 0 = pass, exit 1 = denied.
emulate -L zsh
n=$((RANDOM % 100 + 1)); tries=7
print -P "%F{cyan}The box hides a number, 1-100.%f Find it in $tries guesses."
while (( tries > 0 )); do
    print -n "> guess ($tries left): "
    read -r g </dev/tty || exit 1
    [[ $g == <-> ]] || { print "  (a number)"; continue; }
    if (( g == n )); then print -P "%F{green}Dead on. Pass.%f"; exit 0
    elif (( g < n )); then print "  higher"; else print "  lower"; fi
    (( tries-- ))
done
print -P "%F{red}It was $n. The box wins.%f"; exit 1
