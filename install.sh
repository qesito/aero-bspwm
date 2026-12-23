#!/usr/bin/env bash
# Frutiger Aero bspwm rice - installer
# Copies the configs into ~/.config (backing up whatever is already there),
# installs the wallpaper/sounds and the Selawik font.
# ./install.sh --christmas also applies the Christmas edition on top.

set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP="$HOME/.config-backup-aero-$(date +%Y%m%d-%H%M%S)"
FONT_DIR="$HOME/.local/share/fonts/Selawik"
SELAWIK_URL="https://github.com/microsoft/Selawik/releases/download/1.01/Selawik_Release.zip"

apps=(bspwm sxhkd polybar picom rofi dunst kitty gtk-3.0 gtk-4.0)

christmas=0
case "${1:-}" in
  --christmas) christmas=1 ;;
  "") ;;
  *) echo "usage: $0 [--christmas]" >&2; exit 1 ;;
esac

echo ":: backing up existing configs to $BACKUP"
mkdir -p "$BACKUP"
for app in "${apps[@]}"; do
  if [ -e "$CONFIG/$app" ]; then
    cp -rL "$CONFIG/$app" "$BACKUP/"
    rm -rf "$CONFIG/$app"
  fi
done

echo ":: installing configs"
mkdir -p "$CONFIG"
for app in "${apps[@]}"; do
  cp -r "$REPO/config/$app" "$CONFIG/"
done
chmod +x "$CONFIG"/bspwm/{bspwmrc,start,display_watch.sh} "$CONFIG"/polybar/launch.sh \
         "$CONFIG"/polybar/_scripts/* "$CONFIG"/sxhkd/scripts/*

echo ":: installing helper scripts (mirror, pets-power, steam-gamemode, servermode) into ~/.local/bin"
mkdir -p "$HOME/.local/bin"
for b in mirror pets-power steam-gamemode servermode; do
  [ -e "$HOME/.local/bin/$b" ] && cp -L "$HOME/.local/bin/$b" "$BACKUP/$b"
  install -m 755 "$REPO/bin/$b" "$HOME/.local/bin/$b"
done

echo ":: installing the GameMode config"
[ -e "$CONFIG/gamemode.ini" ] && cp -L "$CONFIG/gamemode.ini" "$BACKUP/gamemode.ini"
cp "$REPO/config/gamemode.ini" "$CONFIG/gamemode.ini"
command -v gamemoded >/dev/null || echo "   (install GameMode for the Steam auto-boost: sudo apt install gamemode libgamemode0:i386)"

echo ":: installing wallpaper and sounds"
mkdir -p "$CONFIG/bspwm/aero"
cp -r "$REPO/assets/." "$CONFIG/bspwm/aero/"
ln -sfn wallpaper.jpg "$CONFIG/bspwm/aero/current-wallpaper"

if [ $christmas = 1 ]; then
  echo ":: applying the Christmas edition"
  cp -r "$REPO/christmas/config/." "$CONFIG/"
  chmod +x "$CONFIG"/polybar/_scripts/*
  cp "$REPO/christmas/wallpaper.jpg" "$CONFIG/bspwm/aero/wallpaper-christmas.jpg"
  ln -sfn wallpaper-christmas.jpg "$CONFIG/bspwm/aero/current-wallpaper"
  command -v xsnow >/dev/null || [ -x /usr/games/xsnow ] ||
    echo "   (install xsnow for falling snow on super + shift + n: sudo apt install xsnow)"
fi

if ! fc-list | grep -qi selawik; then
  echo ":: installing Selawik font"
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/selawik.zip" "$SELAWIK_URL"
  mkdir -p "$FONT_DIR"
  unzip -oq "$tmp/selawik.zip" '*.ttf' -d "$FONT_DIR"
  rm -rf "$tmp"
  fc-cache -f "$FONT_DIR" >/dev/null
fi

if command -v gsettings >/dev/null; then
  gsettings set org.gnome.desktop.interface gtk-theme 'Kali-Light' 2>/dev/null || true
  gsettings set org.gnome.desktop.interface icon-theme 'Flat-Remix-Blue-Light' 2>/dev/null || true
  gsettings set org.gnome.desktop.interface font-name 'Selawik 10' 2>/dev/null || true
fi

if [ ! -x /usr/local/bin/modo ]; then
  echo "   (optional 😈/🤓 study/gaming profiles for the bar: sudo install -m 755 bin/modo /usr/local/bin/modo"
  echo "    && sudo install -m 644 system/cron.d/modo /etc/cron.d/modo   - see 'modo --help')"
fi

echo
echo ":: done! log out and pick the bspwm session (or run: bspc wm -r)"
echo "   your old configs are in $BACKUP"
