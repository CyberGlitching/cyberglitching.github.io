#!/usr/bin/env zsh
# Answer one terminal-trivia question to pass. exit 0 = pass, exit 1 = denied.
emulate -L zsh
typeset -a q a
q=( "Command that prints the working directory?"
    "Default SSH port number?"
    "HTTP status code for Not Found?"
    "Secure web protocol (acronym)?"
    "Command to list directory contents?"
    "Signal number for SIGKILL?"
    "File that maps hostnames to IPs locally?" )
a=( "pwd" "22" "404" "https" "ls" "9" "hosts" )
i=$((RANDOM % ${#q} + 1))
print -P "%F{cyan}Answer to pass:%f ${q[$i]}"
print -n "> "
read -r ans </dev/tty || exit 1
if [[ ${(L)ans} == *${(L)a[$i]}* && -n $ans ]]; then
    print -P "%F{green}Correct.%f"; exit 0
else
    print -P "%F{red}Wrong (it was '${a[$i]}'). The box wins.%f"; exit 1
fi
