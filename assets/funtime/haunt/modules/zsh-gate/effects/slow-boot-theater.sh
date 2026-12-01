#!/usr/bin/env zsh
emulate -L zsh
steps=(
 "Reticulating splines"
 "Summoning daemons"
 "Checking box for ghosts"
 "Rotating the flux"
 "Consulting the oracle"
)
for s in $steps; do
    print -n "  [    ] $s"
    sleep 0.3
    print -P "\r  [%F{green} OK %f] $s"
done
print -P "%F{green}all systems nominal.%f"
exit 0
