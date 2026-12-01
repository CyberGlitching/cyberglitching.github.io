#!/usr/bin/env zsh
emulate -L zsh
f="the segfault you fear is already in your code"
command -v fortune >/dev/null && f=$(fortune -s 2>/dev/null)
if command -v cowsay >/dev/null; then
    print -r -- "$f" | cowsay 2>/dev/null
else
    print -P "%F{yellow}fortune:%f $f"
fi
exit 0
