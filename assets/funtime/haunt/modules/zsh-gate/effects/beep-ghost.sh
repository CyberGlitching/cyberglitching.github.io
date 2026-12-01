#!/usr/bin/env zsh
emulate -L zsh
for i in {1..3}; do print -n "\a"; sleep 0.4; done
print -P "%F{242}(did you hear that? the box did.)%f"
exit 0
