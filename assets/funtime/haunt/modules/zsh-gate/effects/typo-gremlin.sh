#!/usr/bin/env zsh
emulate -L zsh
cmds=(ls cd grep cat nmap curl ssh git)
bad=(sl cdd grpe caat nmpa crul shh gti)
i=$((RANDOM%${#cmds}+1))
print -P "%F{yellow}zsh:%f correct '${bad[$i]}' to '${cmds[$i]}'? [nyae] %F{242}(the gremlin was here)%f"
exit 0
