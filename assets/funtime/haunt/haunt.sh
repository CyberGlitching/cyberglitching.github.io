#!/usr/bin/env bash
set -euo pipefail

LIB="/usr/local/lib/haunt"
SELFDIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
# Run from the repo if modules are there; otherwise fall back to the installed
# copy, so `haunt` keeps working (status/panic/etc.) even if you delete the repo.
if [[ -d "$SELFDIR/modules" ]]; then MODSRC="$SELFDIR/modules"; STATE="$SELFDIR/state"
else MODSRC="$LIB/modules"; STATE="$LIB"; fi
STAGED="$STATE/staged.list"
mkdir -p "$STATE"; touch "$STAGED"

need_root() { [[ $EUID -eq 0 ]] || { echo "run as root: sudo $0 $*" >&2; exit 1; }; }
modules()   { for d in "$MODSRC"/*/; do [[ -f "$d/meta" ]] && basename "$d"; done; }
is_staged() { grep -qxF "$1" "$STAGED"; }

cmd_list() {
    printf "%-16s %-6s %-8s %s\n" MODULE CHAOS STAGED DESC
    for m in $(modules); do
        ( source "$MODSRC/$m/meta"
          s=no; is_staged "$m" && s=yes
          printf "%-16s %-6s %-8s %s\n" "$NAME" "${CHAOS:-?}" "$s" "$DESC" )
    done
}
cmd_stage()   { grep -qx "$1" <<< "$(modules)" || { echo "no such module: $1" >&2; exit 1; }; is_staged "$1" || echo "$1" >> "$STAGED"; }
cmd_unstage() { grep -vxF "$1" "$STAGED" > "$STAGED.tmp" || true; mv "$STAGED.tmp" "$STAGED"; }

cmd_apply() {
    need_root apply
    mkdir -p "$LIB"
    if [[ "$MODSRC" != "$LIB/modules" ]]; then rm -rf "$LIB/modules"; cp -a "$MODSRC" "$LIB/modules"; fi
    cp -a "$STAGED" "$LIB/staged.list" 2>/dev/null || true
    install -m 755 "$(readlink -f "$0")" /usr/local/sbin/haunt 2>/dev/null || true
    for m in $(modules); do
        if is_staged "$m"; then "$LIB/modules/$m/module.sh" install
        else "$LIB/modules/$m/module.sh" uninstall 2>/dev/null || true; fi
    done
}
cmd_status() { for m in $(modules); do "$MODSRC/$m/module.sh" status 2>/dev/null || true; done; }
cmd_panic() {
    need_root panic
    for m in $(modules); do
        "$MODSRC/$m/module.sh" uninstall 2>/dev/null || true
        [[ -x "$LIB/modules/$m/module.sh" ]] && "$LIB/modules/$m/module.sh" uninstall 2>/dev/null || true
    done
    : > "$STAGED"; [[ -f "$LIB/staged.list" ]] && : > "$LIB/staged.list"
    echo "PANIC: all modules disabled and system restored."
}

case "${1:-list}" in
    list)    cmd_list ;;
    stage)   cmd_stage "${2:?module name}" ;;
    unstage) cmd_unstage "${2:?module name}" ;;
    apply)   cmd_apply ;;
    status)  cmd_status ;;
    panic)   cmd_panic ;;
    *) echo "usage: sudo $0 {list | stage <m> | unstage <m> | apply | status | panic}" >&2; exit 1 ;;
esac
