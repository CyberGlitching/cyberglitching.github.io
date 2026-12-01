#!/usr/bin/env zsh
emulate -L zsh
msg="the box has flipped your reality for a moment"
r=$(print -r -- "$msg" | rev 2>/dev/null)
print -P "%F{cyan}!yad sdrawkcab%f"
print -r -- "$r"
exit 0
