#!/usr/bin/env zsh
emulate -L zsh
total=$((RANDOM%4000+2000))
print -P "%F{cyan}Installing $total critical box updates...%f"
w=30
for p in 0 18 37 55 72 88 100; do
    filled=$(( p*w/100 )); bar=""
    for (( i=0;i<w;i++ )); do (( i<filled )) && bar+="#" || bar+="-"; done
    print -n "\r  [$bar] ${p}%"
    sleep 0.3
done
print ""
exit 0
