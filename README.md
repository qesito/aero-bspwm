# ✨ aero-bspwm

A **Frutiger Aero** rice for bspwm: frosted glass, sky blues, soft shadows and round corners everywhere. It's the mid-2000s "optimistic future" look, with bubbles, water, clouds and a cat in a bubble.

![desktop](screenshots/desktop.png)
![launcher](screenshots/launcher.png)

## What's inside

| Part | What it does |
|---|---|
| **bspwm** | 12px gaps, thin sky-blue borders |
| **picom** | 14px rounded corners, soft navy shadows, `dual_kawase` glass blur |
| **polybar** | Floating rounded glass bar, navy text, aero-blue accents |
| **rofi** | Glass launcher with a pill search bar + matching power menu |
| **dunst** | Rounded glass notification cards |
| **kitty** | "Deep ocean" translucent color scheme, rounded powerline tabs |
| **GTK** | Kali-Light theme + Flat-Remix-Blue-Light icons |
| **Font** | [Selawik](https://github.com/microsoft/Selawik), Microsoft's open Segoe-style font (Frutiger's close relative) for UI, FiraCode Nerd Font for the terminal/icons |

### Palette

| | | |
|---|---|---|
| ![](https://placehold.co/16/1E88E5/1E88E5.png) `#1E88E5` aero blue | ![](https://placehold.co/16/6CC4FF/6CC4FF.png) `#6CC4FF` sky | ![](https://placehold.co/16/28C8E6/28C8E6.png) `#28C8E6` aqua |
| ![](https://placehold.co/16/EAF7FF/EAF7FF.png) `#EAF7FF` glass | ![](https://placehold.co/16/0B3A66/0B3A66.png) `#0B3A66` navy | ![](https://placehold.co/16/6CC24A/6CC24A.png) `#6CC24A` grass |

## 🎄 Christmas edition

![christmas](screenshots/christmas.png)

An optional seasonal layer on top of the Aero look. It keeps the frosted glass and sky blues and adds:

- a wallpaper where the bubble pets wear Santa hats, with fairy lights, falling snow and a snow blanket (`christmas/make-wallpaper.py` paints it over the Aero wallpaper)
- holly red `#D3203A` and pine green `#1F9D55` accents in polybar, rofi, dunst and kitty, and an icy-blue window shadow
- a ❄ by the clock and a 🎄 **days-to-Christmas countdown** in the bar (it says "Merry Christmas!" on the 25th)
- **real falling snow** with Santa and his reindeer over your windows: `super + shift + n` (or click the countdown) turns it on and off. It needs `xsnow` (`sudo apt install xsnow`), and clicks pass through the snow.

```sh
./install.sh --christmas
```

To go back to plain Aero after the holidays, run `./install.sh` again.

## Install

Dependencies (Debian/Kali names):

```sh
sudo apt install bspwm sxhkd polybar picom rofi dunst kitty feh mpv \
  maim xclip pamixer brightnessctl slock libnotify-bin fonts-firacode
# optional, for the snow toggle:
sudo apt install xsnow
```

You'll also want [FiraCode Nerd Font](https://www.nerdfonts.com/font-downloads) for the bar icons, plus the Kali-Light GTK theme and Flat-Remix-Blue-Light icons (already there on Kali).

```sh
git clone https://github.com/qesito/aero-bspwm.git
cd aero-bspwm
./install.sh
```

The installer backs up your current configs to `~/.config-backup-aero-<date>` first, copies everything into `~/.config`, puts the wallpaper and sounds in `~/.config/bspwm/aero/`, and downloads Selawik into `~/.local/share/fonts`. Then log into the bspwm session.

> Some bits are laptop-specific (touchpad/trackpoint `xinput` lines in `bspwm/start`, the dual battery module, `intel_backlight`). They're harmless elsewhere, but tweak them for your hardware.

## Keybindings

| Keys | Action |
|---|---|
| `super + Return` | kitty |
| `super + d` | app launcher |
| `super + Tab` | window switcher |
| `super + shift + f` | firefox |
| `super + q` | close window |
| `super + m` | toggle monocle |
| `super + r` | rotate tree |
| `super + ←/→` | previous / next workspace |
| `super + alt + ←/→` | send window to previous / next workspace |
| `super + x` | lock (slock) |
| `super + p` | toggle focus-follows-mouse |
| `super + shift + n` | toggle falling snow (xsnow) |
| `Print` / `shift + Print` | screenshot screen / region to clipboard |
| `super + Escape` | restart bspwm |
| `alt + shift + Escape` | reload sxhkd |
| `super + alt + Escape` | quit bspwm |

See `config/sxhkd/sxhkdrc` for the full list.

## Credits

- Started from the **bspwn** dotfiles (GPL-2.0), then restyled into Frutiger Aero.
- Font: [Selawik](https://github.com/microsoft/Selawik) by Microsoft (SIL OFL 1.1), downloaded by the installer rather than bundled.
- Wallpaper and startup sounds are internet finds; all rights belong to their original creators. The wallpaper was upscaled 4x with [Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN).
- Falling snow by [xsnow](https://www.ratrabbit.nl/ratrabbit/xsnow/).

## License

GPL-2.0, see [LICENSE](LICENSE).
