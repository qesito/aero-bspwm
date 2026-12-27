#!/bin/bash
# Keeps polybar running, and mirrors the laptop onto any external screen as soon as it
# is plugged in (sound included); when it is unplugged, everything goes back to the laptop.
mirror="$HOME/.local/bin/mirror"
connected() { cat /sys/class/drm/card*-HDMI-*/status /sys/class/drm/card*-DP-*/status 2>/dev/null | grep -c '^connected'; }

# PulseAudio remembers the last output: if the laptop was shut down with the TV plugged in and
# started without it, sound would keep going to an HDMI port with nothing on it.
audio_unstick_hdmi() {
    local card
    card=$(pactl list cards 2>/dev/null | awk '
        $1 == "Name:" { c = $2 }
        /Active Profile: output:hdmi/ && c ~ /^alsa_card\.pci/ { print c; exit }')
    [[ -n $card ]] || return 0
    pactl set-card-profile "$card" output:analog-stereo+input:analog-stereo 2>/dev/null \
        || pactl set-card-profile "$card" output:analog-stereo 2>/dev/null
}

last=$(connected)
if (( last > 0 )); then
    "$mirror" >/dev/null 2>&1                     # screen already plugged in at login
else
    audio_unstick_hdmi
fi

while sleep 2; do
    "$HOME/.config/polybar/launch.sh" --if-missing
    now=$(connected)
    [[ $now == "$last" ]] && continue
    sleep 2                                       # let the screen finish waking up
    now=$(connected)
    if (( now > 0 )); then "$mirror" >/dev/null 2>&1; else "$mirror" off >/dev/null 2>&1; fi
    last=$now
done
