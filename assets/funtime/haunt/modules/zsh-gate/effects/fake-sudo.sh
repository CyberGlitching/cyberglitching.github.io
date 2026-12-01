#!/usr/bin/env zsh
emulate -L zsh
print -P "%F{red}[sudo]%f the box demands a riddle answered, not a password:"
print "  What runs but never walks, has a mouth but never talks? (a river)"
print -n "  > "; read -r _ </dev/tty
print -P "%F{red}  denied.%f"
exit 0
