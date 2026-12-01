#!/usr/bin/env zsh
# Rock-paper-scissors vs the box. Best of 3. exit 0 = you pass, exit 1 = denied.
emulate -L zsh

moves=(rock paper scissors)
icon=(🪨 📄 ✂️)
win=0; lose=0

print -P "%F{cyan}The box bars your way.%f  🪨 📄 ✂️"
print "Beat it best-of-3 to enter. (r)ock / (p)aper / (s)cissors"

while (( win < 2 && lose < 2 )); do
    print -n "> your move: "
    read -r ans </dev/tty || exit 1
    case "${ans:l}" in
        r*) you=1 ;; p*) you=2 ;; s*) you=3 ;;
        q*) exit 1 ;;
        *)  print "  (r/p/s)"; continue ;;
    esac
    box=$((RANDOM % 3 + 1))
    print "  you: ${icon[$you]} ${moves[$you]}   box: ${icon[$box]} ${moves[$box]}"
    if (( you == box )); then
        print "  tie."
    elif (( (you - box + 3) % 3 == 1 )); then
        (( win++ )); print -P "  %F{green}round to you%f  ($win-$lose)"
    else
        (( lose++ )); print -P "  %F{red}round to the box%f  ($win-$lose)"
    fi
done

if (( win >= 2 )); then
    print -P "%F{green}You beat the box. Welcome in.%f"
    exit 0
else
    print -P "%F{red}The box wins.%f"
    exit 1
fi
