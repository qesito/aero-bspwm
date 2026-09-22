#!/usr/bin/env bash
# Frutiger Aero bspwm rice - installer
# Copies the configs into ~/.config (backing up whatever is already there),
# installs the wallpaper/sounds and the Selawik font.

set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP="$HOME/.config-backup-aero-$(date +%Y%m%d-%H%M%S)"
FONT_DIR="$HOME/.local/share/fonts/Selawik"
SELAWIK_URL="https://github.com/microsoft/Selawik/releases/download/1.01/Selawik_Release.zip"

apps=(bspwm sxhkd polybar picom rofi dunst kitty gtk-3.0 gtk-4.0)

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
chmod +x "$CONFIG"/bspwm/{bspwmrc,start} "$CONFIG"/polybar/launch.sh \
         "$CONFIG"/polybar/_scripts/* "$CONFIG"/sxhkd/scripts/*

echo ":: installing wallpaper and sounds"
mkdir -p "$CONFIG/bspwm/aero"
cp -r "$REPO/assets/." "$CONFIG/bspwm/aero/"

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

echo
echo ":: done! log out and pick the bspwm session (or run: bspc wm -r)"
echo "   your old configs are in $BACKUP"
