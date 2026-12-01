#!/usr/bin/env zsh
# Theatrical only — does NOT edit /etc/hosts. Just prints a fake hijack notice.
emulate -L zsh
sites=(google.com github.com stackoverflow.com youtube.com)
s=${sites[$((RANDOM%${#sites}+1))]}
print -P "%F{yellow}(the box whispers to your resolver)%f"
print "  127.0.0.1   $s   # redirected to: the void"
exit 0
