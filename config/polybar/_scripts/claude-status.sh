#!/usr/bin/env bash
# Indicador de Claude Code para polybar (idea tomada de github.com/rippsec/bspwn).
#   claude-status.sh set busy|wait|done   lo llaman los hooks de ~/.claude/settings.json (JSON por stdin)
#   claude-status.sh end                  la sesión se cerró
#   claude-status.sh watch                bucle para el módulo de polybar (tail = true)
#   claude-status.sh clear                quita las sesiones terminadas (click en el ícono)
# Un archivo de estado por sesión en $XDG_RUNTIME_DIR/claude-bar. Se muestra el más urgente:
#   wait (te espera, campana roja) > busy (cocinando, spinner [/] [-] [\] [|]) > done (listo, palomita).
# Al pasar a "done" suena un ding. CLAUDE_DING=none lo silencia; CLAUDE_DING=/ruta usa otro sonido.

DIR="${XDG_RUNTIME_DIR:-/tmp}/claude-bar"
DING="${CLAUDE_DING:-$HOME/.local/share/sounds/claude-ding.oga}"
[[ -f $DING || $DING == none ]] || DING="$HOME/.config/bspwm/aero/sounds/claude-ding.oga"   # where install.sh puts it

session_id() {
    local id
    id=$(jq -r '.session_id // empty' 2>/dev/null)
    id=${id//[^A-Za-z0-9_-]/}
    echo "${id:-default}"
}

ding() {
    [[ $DING == none || ! -f $DING ]] && return
    if command -v paplay >/dev/null; then setsid -f paplay "$DING" >/dev/null 2>&1
    else setsid -f mpv --no-video --really-quiet "$DING" >/dev/null 2>&1; fi
}

case "$1" in
    set)
        state=$2
        [[ $state =~ ^(busy|wait|done)$ ]] || exit 0
        mkdir -p "$DIR"
        f="$DIR/$(session_id)"
        [[ -f $f && $(<"$f") == "$state" ]] && exit 0
        echo "$state" >"$f"
        [[ $state == done ]] && ding
        ;;
    end)
        rm -f "$DIR/$(session_id)"
        ;;
    clear)
        grep -lx done "$DIR"/* 2>/dev/null | xargs -r rm -f
        ;;
    watch)
        SPIN=('[/]' '[-]' '[\]' '[|]')
        RED='#D3203A' BLUE='#1E88E5' GREEN='#1F9D55'
        mkdir -p "$DIR"
        # "listo" se va solo a los 10 min; sesiones sin cambios en 12 h se dan por muertas.
        prune() { find "$DIR" -type f \( -mmin +720 -o \( -mmin +10 -exec grep -qx done {} \; \) \) -delete 2>/dev/null; }
        # Dormir sin crear procesos: read con timeout sobre un pipe que nunca manda nada.
        exec {NAP}<> <(:)
        nap() { read -rt "$1" -u "$NAP" _ 2>/dev/null; }
        i=0; last=; pruned=$SECONDS
        prune
        while :; do
            (( SECONDS - pruned >= 30 )) && { prune; pruned=$SECONDS; }
            w=0 b=0 d=0
            for f in "$DIR"/*; do
                [[ -f $f ]] || continue
                read -r s <"$f"
                case $s in wait) w=$((w+1)) ;; busy) b=$((b+1)) ;; done) d=$((d+1)) ;; esac
            done
            if   (( w )); then out="%{F$RED}%{T3}󰂞%{T-} te espera%{F-}"
            elif (( b )); then out="%{F$BLUE}${SPIN[i]} cocinando%{F-}"; (( b > 1 )) && out+=" $b"
            elif (( d )); then out="%{F$GREEN}%{u$GREEN}%{+u}%{T3}󰄬%{T-} listo%{-u}%{F-}"
            else out=""; fi
            [[ $out != "$last" ]] && { echo "$out"; last=$out; }
            if (( b && !w )); then i=$(( (i + 1) % 4 )); nap 0.15; else i=0; nap 0.5; fi
        done
        ;;
    *) echo "uso: claude-status.sh set busy|wait|done | end | watch | clear" >&2; exit 1 ;;
esac
exit 0
