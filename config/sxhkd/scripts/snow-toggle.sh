#!/bin/bash
# Toggle xsnow (falling snow + Santa) on the desktop.
# xsnow doesn't exit on SIGTERM, so ask it via ~/.xsnowstop and SIGKILL as a fallback.
XSNOW=$(command -v xsnow || echo /usr/games/xsnow)
if [ ! -x "$XSNOW" ]; then
  notify-send -a "Snow" "❄ xsnow isn't installed" "sudo apt install xsnow"
  exit 1
fi
if pgrep -x xsnow >/dev/null; then
  touch "$HOME/.xsnowstop"
  for _ in 1 2 3 4 5 6; do pgrep -x xsnow >/dev/null || break; sleep 0.5; done
  pkill -KILL -x xsnow
  rm -f "$HOME/.xsnowstop"
  notify-send -a "Snow" "❄ Snow off" "The blizzard has stopped"
else
  rm -f "$HOME/.xsnowstop"
  setsid -f "$XSNOW" -nomenu -above -notrees -stars 0 -moon 0 -aurora 0 -showbirds 0 >/dev/null 2>&1
  notify-send -a "Snow" "❄ Snow on" "Let it snow~"
fi
