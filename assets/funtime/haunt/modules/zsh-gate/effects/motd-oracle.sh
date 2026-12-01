#!/usr/bin/env zsh
emulate -L zsh
msgs=(
 "The box sees what you compiled last summer."
 "Every command is remembered. Especially that one."
 "You are 1 of 250. Today you were chosen."
 "root is a state of mind. You are not in it."
 "Somewhere, a process is waiting. For you."
 "The flag was inside you all along. (It wasn't.)"
)
print -P "%F{magenta}oracle:%f ${msgs[$((RANDOM%${#msgs}+1))]}"
exit 0
