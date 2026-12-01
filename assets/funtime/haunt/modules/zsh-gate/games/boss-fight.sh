#!/usr/bin/env zsh
# Boss fight: survive 3 rounds of mixed challenges. Hard. Big flag on win.
emulate -L zsh
zmodload zsh/datetime 2>/dev/null
print -P "%F{magenta}%B== THE BOX AWAKENS ==%b%f  Clear 3 trials to pass."

# Trial 1: fast math
a=$((RANDOM%40+10)); b=$((RANDOM%40+10))
print -n "1) $a + $b = "; read -r r </dev/tty; [[ $r == $((a+b)) ]] || { print -P "%F{red}Wrong.%f"; exit 1; }
print -P "%F{green}ok%f"

# Trial 2: memory
seq=""; for i in {1..5}; do seq+="$((RANDOM%10))"; done
print "2) memorize: $seq"; sleep 2; clear 2>/dev/null
print -n "   type it: "; read -r r </dev/tty; [[ $r == $seq ]] || { print -P "%F{red}Wrong ($seq).%f"; exit 1; }
print -P "%F{green}ok%f"

# Trial 3: reverse a word
words=(kernel daemon packet socket exploit payload); w=${words[$((RANDOM%${#words}+1))]}
rev_w=$(print -r -- "$w" | rev)
print -n "3) reverse '$w': "; read -r r </dev/tty; [[ ${r:l} == $rev_w ]] || { print -P "%F{red}Wrong ($rev_w).%f"; exit 1; }

print -P "%F{magenta}%BThe box bows. You win.%b%f"
exit 0
