#!/usr/bin/env bash
# Indicador de modo para polybar: 😈 modo diablo (vacaciones/gaming), 🤓 modo universidad (estudio).
#   modo-status.sh          imprime el emoji del modo actual
#   modo-status.sh toggle   cambia al otro modo (doble click en la barra)
actual=$(cat /var/lib/modo/actual 2>/dev/null)

if [[ ${1:-} == toggle ]]; then
    if [[ $actual == diablo ]]; then sudo -n /usr/local/bin/modo universidad; else sudo -n /usr/local/bin/modo diablo; fi >/dev/null 2>&1
    exit 0
fi

case $actual in
    diablo)      echo "%{T5}😈%{T-}" ;;
    universidad) echo "%{T5}🤓%{T-}" ;;
    *)           echo "%{F#7FA7C9}?%{F-}" ;;
esac
