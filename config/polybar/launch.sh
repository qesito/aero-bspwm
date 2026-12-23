#!/bin/bash
# (Re)start polybar so it fits the current screen size.
#   launch.sh              restart it
#   launch.sh --if-missing start it only if it is not running (used by the watchdog)
exec 8>"${XDG_RUNTIME_DIR:-/tmp}/polybar-launch.lock"
flock -w 10 8 || exit 0
if [[ $1 == --if-missing ]]; then
    pgrep -x polybar >/dev/null && exit 0
else
    pkill -x polybar
    for _ in $(seq 50); do pgrep -x polybar >/dev/null || break; sleep 0.1; done
    pkill -9 -x polybar 2>/dev/null
fi
setsid -f polybar -q -r main -c ~/.config/polybar/config.ini >/dev/null 2>&1 8>&- </dev/null
