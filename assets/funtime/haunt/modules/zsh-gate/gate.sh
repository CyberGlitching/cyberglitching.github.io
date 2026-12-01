# haunt chaos engine — sourced from /etc/zsh/zshrc for interactive shells.
# Fail-open by design: a broken effect never blocks the shell. Only losing a
# GAME ends the shell (reopen to re-roll). Games reward a flag on a win.
#
#   1/HAUNT_START_ODDS  roll on shell startup     (default 1/250)
#   1/HAUNT_CMD_ODDS    roll after each command   (default 1/400)
# The thing that fires is picked at random from games/ + effects/.

[[ -o interactive ]] || return 0
[[ -n ${HAUNT_SKIP:-} ]] && return 0

_HAUNT_DIR=/usr/local/lib/haunt/zsh-gate
_HAUNT_START_ODDS=${HAUNT_START_ODDS:-250}
_HAUNT_CMD_ODDS=${HAUNT_CMD_ODDS:-400}

_haunt_fire() {
    emulate -L zsh
    local games effects pool pick
    games=($_HAUNT_DIR/games/*.sh(.N))
    effects=($_HAUNT_DIR/effects/*.sh(.N))
    pool=($games $effects)
    (( ${#pool} )) || return 0
    pick=${pool[$((RANDOM % ${#pool} + 1))]}
    print -r -- "$(date '+%F %T') ${pick:t:r}" >> /tmp/haunt-fired.log 2>/dev/null
    if [[ $pick == */games/* ]]; then
        if HAUNT_SKIP=1 zsh "$pick"; then
            HAUNT_SKIP=1 zsh "$_HAUNT_DIR/reward.sh" "${pick:t:r}" 2>/dev/null || true
        else
            print -P "%F{red}The box won. Close this terminal and reopen to try your luck again.%f"
            exit 1
        fi
    else
        HAUNT_SKIP=1 zsh "$pick" 2>/dev/null || true
    fi
}

_haunt_precmd() {
    [[ -n ${HAUNT_SKIP:-} ]] && return
    (( RANDOM % _HAUNT_CMD_ODDS == 0 )) && _haunt_fire
}
autoload -Uz add-zsh-hook 2>/dev/null && add-zsh-hook precmd _haunt_precmd 2>/dev/null

(( RANDOM % _HAUNT_START_ODDS == 0 )) && _haunt_fire
return 0
