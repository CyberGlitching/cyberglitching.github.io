#!/usr/bin/env zsh
emulate -L zsh
print -P "%F{242}the box reviews your history...%f"
lines=(
 "  666  sudo summon --daemon"
 "  667  rm -rf / --no-preserve-sanity   # (aborted)"
 "  668  ssh ghost@localhost"
 "  669  echo 'is anyone there' > /dev/null"
 "  670  make me a sandwich"
)
for l in ${(f)"$(print -l $lines | shuf 2>/dev/null | head -3)"}; do print "$l"; sleep 0.2; done
exit 0
