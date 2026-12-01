#!/usr/bin/env zsh
emulate -L zsh
print -P "%F{red}%BKernel panic - not syncing: VFS: Unable to mount root fs%b%f"
print "CPU: 0 PID: 1 Comm: haunt Tainted: G    B   O"
for i in {1..4}; do print "  [<ffff$((RANDOM))>] ? mischief_handler+0x$((RANDOM%99))/0x100"; sleep 0.2; done
print "---[ end Kernel panic ]---"
exit 0
