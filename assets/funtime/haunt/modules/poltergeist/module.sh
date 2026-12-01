#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
DEST="/usr/local/lib/haunt/poltergeist"
TARGET_USER="${TARGET_USER:-${SUDO_USER:-root}}"
USER_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"; USER_HOME="${USER_HOME:-/root}"
AUTOSTART="$USER_HOME/.config/autostart/haunt-poltergeist.desktop"

install() {
    mkdir -p "$DEST"
    cp -a "$DIR/daemon.sh" "$DEST/daemon.sh"
    cp -a "$DIR/ambient" "$DEST/ambient"
    chmod +x "$DEST/daemon.sh" "$DEST/ambient/"*.sh 2>/dev/null || true
    mkdir -p "$USER_HOME/.config/autostart"
    cat > "$AUTOSTART" <<EOF
[Desktop Entry]
Type=Application
Name=haunt poltergeist
Comment=background ambient haunting
Exec=$DEST/daemon.sh
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
    chown -R "$TARGET_USER":"$TARGET_USER" "$USER_HOME/.config/autostart" 2>/dev/null || true
}
uninstall() {
    rm -f "$AUTOSTART"
    pkill -f "$DEST/daemon.sh" 2>/dev/null || true
    pkill -f poltergeist/daemon.sh 2>/dev/null || true
    local orig="$USER_HOME/.haunt_wallpaper_orig"
    if [[ -f "$orig" ]] && command -v xfconf-query >/dev/null; then
        local saved; saved="$(cat "$orig")"
        while IFS= read -r p; do
            [[ -z "$p" ]] && continue
            sudo -u "$TARGET_USER" xfconf-query -c xfce4-desktop -p "$p" -s "$saved" 2>/dev/null || true
        done < <(sudo -u "$TARGET_USER" xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/last-image$')
    fi
}
status() {
    if pgrep -f "$DEST/daemon.sh" >/dev/null 2>&1; then echo "poltergeist: running"
    elif [[ -f "$AUTOSTART" ]]; then echo "poltergeist: installed (will start at next login)"
    else echo "poltergeist: not installed"; fi
}

case "${1:-status}" in
    install) install ;; uninstall) uninstall ;; status) status ;;
    start|stop) : ;;
    *) echo "usage: $0 {install|uninstall|status}" >&2; exit 1 ;;
esac
