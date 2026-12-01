#!/usr/bin/env zsh
emulate -L zsh
fakes=(the_box_was_here.txt do_not_open/ .secret_flag.swp youre_being_watched README_FROM_THE_BOX.md)
f=${fakes[$((RANDOM%${#fakes}+1))]}
print -P "%F{cyan}(the box slips a file into your vision)%f"
print "total 0"
print "drwxr-xr-x  2 box  box   4096 $(date '+%b %e %H:%M') $f"
exit 0
