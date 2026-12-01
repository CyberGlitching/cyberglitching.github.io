#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
DEST="/usr/local/lib/haunt/zsh-gate"
ZSHRC="/etc/zsh/zshrc"
M0="# >>> haunt zsh-gate >>>"
M1="# <<< haunt zsh-gate <<<"

remove_block() { [[ -f "$ZSHRC" ]] && sed -i "\|$M0|,\|$M1|d" "$ZSHRC" || true; }

install() {
    mkdir -p "$DEST"
    cp -a "$DIR/gate.sh" "$DEST/gate.sh"
    cp -a "$DIR/reward.sh" "$DEST/reward.sh"
    cp -a "$DIR/games" "$DEST/games"
    cp -a "$DIR/effects" "$DEST/effects"
    chmod +x "$DEST/gate.sh" "$DEST/reward.sh" "$DEST/games/"*.sh "$DEST/effects/"*.sh 2>/dev/null || true
    [[ -f "$ZSHRC" ]] || { mkdir -p "$(dirname "$ZSHRC")"; : > "$ZSHRC"; }
    remove_block
    { echo "$M0"
      echo '[[ -o interactive ]] && [[ -r /usr/local/lib/haunt/zsh-gate/gate.sh ]] && source /usr/local/lib/haunt/zsh-gate/gate.sh'
      echo "$M1"
    } >> "$ZSHRC"
}
uninstall() {
    remove_block
    rm -rf "$DEST"
}
status() {
    if grep -qF "$M0" "$ZSHRC" 2>/dev/null; then echo "zsh-gate: installed"; else echo "zsh-gate: not installed"; fi
}

case "${1:-status}" in
    install) install ;; uninstall) uninstall ;; status) status ;;
    start|stop) : ;;
    *) echo "usage: $0 {install|uninstall|status}" >&2; exit 1 ;;
esac
