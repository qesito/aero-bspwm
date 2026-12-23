#!/bin/bash
# Keeps polybar running, and mirrors the laptop onto any external screen as soon as it
# is plugged in (sound included); when it is unplugged, everything goes back to the laptop.
mirror="$HOME/.local/bin/mirror"
connected() { cat /sys/class/drm/card*-HDMI-*/status /sys/class/drm/card*-DP-*/status 2>/dev/null | grep -c '^connected'; }

last=$(connected)
(( last > 0 )) && "$mirror" >/dev/null 2>&1      # screen already plugged in at login

while sleep 2; do
    "$HOME/.config/polybar/launch.sh" --if-missing
    now=$(connected)
    [[ $now == "$last" ]] && continue
    sleep 2                                       # let the screen finish waking up
    now=$(connected)
    if (( now > 0 )); then "$mirror" >/dev/null 2>&1; else "$mirror" off >/dev/null 2>&1; fi
    last=$now
done
