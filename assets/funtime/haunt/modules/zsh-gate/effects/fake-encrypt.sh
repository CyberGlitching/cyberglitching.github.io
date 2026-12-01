#!/usr/bin/env zsh
emulate -L zsh
print -P "%F{red}%B!! YOUR FILES HAVE BEEN ENCRYPTED BY THE BOX !!%b%f"
for f in documents photos secrets.kdbx taxes.pdf; do
    print -n "  encrypting $f"; sleep 0.3; print -P "  %F{red}[locked]%f"
done
print -P "%F{yellow}Send 3 flags to recover, or lose them forever.%f"
exit 0
