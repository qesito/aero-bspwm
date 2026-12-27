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

## Extras

### 🍳 Claude Code indicator

When a [Claude Code](https://claude.com/claude-code) session is running, the bar shows what it is doing, next to the clock:

| Bar | Meaning |
|---|---|
| `[/] [-] [\] [|] cocinando` (blue spinner) | Claude is working ("cooking") |
| 🔔 `te espera` (red) | it asked you something or needs a permission |
| ✔ `listo` (green, underlined) + toaster **ding** | finished. Goes away after 10 min or with a click |

With several sessions open it shows how many are cooking. `config/polybar/_scripts/claude-status.sh` is fed by hooks; add them to `~/.claude/settings.json` (needs `jq` and `paplay`):

```json
"hooks": {
  "UserPromptSubmit": [{"hooks": [{"type": "command", "command": "~/.config/polybar/_scripts/claude-status.sh set busy 2>/dev/null || true", "timeout": 5}]}],
  "PreToolUse":   [{"matcher": "AskUserQuestion|ExitPlanMode", "hooks": [{"type": "command", "command": "~/.config/polybar/_scripts/claude-status.sh set wait 2>/dev/null || true", "timeout": 5}]}],
  "PostToolUse":  [{"matcher": "*", "hooks": [{"type": "command", "command": "~/.config/polybar/_scripts/claude-status.sh set busy 2>/dev/null || true", "timeout": 5}]}],
  "Notification": [{"matcher": "permission_prompt|elicitation_dialog", "hooks": [{"type": "command", "command": "~/.config/polybar/_scripts/claude-status.sh set wait 2>/dev/null || true", "timeout": 5}]}],
  "Stop":         [{"hooks": [{"type": "command", "command": "~/.config/polybar/_scripts/claude-status.sh set done 2>/dev/null || true", "timeout": 5}]}],
  "SessionEnd":   [{"hooks": [{"type": "command", "command": "~/.config/polybar/_scripts/claude-status.sh end 2>/dev/null || true", "timeout": 5}]}]
}
```

`export CLAUDE_DING=none` mutes the ding; `CLAUDE_DING=/path/to/sound` uses another one.

### 😈 / 🤓 Study and gaming profiles (`modo`)

`bin/modo` switches the machine between two profiles without uninstalling anything:

- `modo diablo` (holidays): stops and disables the school/lab stack (Docker, which comes back on demand, Ollama, VirtualBox) and the background scans and update timers (lynis, chkrootkit, ClamAV updates, apt, plocate...), so the resources go to games.
- `modo universidad`: turns all of that back on.
- `modo programar 2027-01-25 universidad` switches by itself on that day; the cron job in `system/cron.d/modo` checks every hour and at boot, so it still happens if the laptop was off.

The bar shows 😈 or 🤓; double click switches. Install it with `sudo install -m 755 bin/modo /usr/local/bin/modo && sudo install -m 644 system/cron.d/modo /etc/cron.d/modo`. The double click calls `sudo -n`, so it needs passwordless sudo for `modo`. Edit the service lists at the top of the script to fit your machine.

### 🖥️ Server mode (lid closed, laptop keeps running)

The server button next to 😈/🤓 (or `super + ctrl + s`, or `servermode on|off|status`) keeps the laptop running with the lid closed, for playing on the TV or using it remotely:

- **TV or another screen plugged in:** the TV keeps going as it is, and only the laptop panel and keyboard lights go dark.
- **No other screen:** the session locks and the screen turns off; downloads, ssh and everything else keep running.
- The screen doesn't blank from inactivity while it's on. On battery it turns itself off below `SERVER_BATTERY_MIN` % (default 20, set it in `~/.config/servermode.conf`), and then the laptop does the normal thing.
- **Safe by design:** the lid is ignored only while `servermode` holds a logind inhibitor lock (`systemd-inhibit`). If the process dies, the lock goes with it and the lid works normally again. It is off after every reboot.

With server mode off the lid behaves normally (suspend). By default logind also ignores the lid while an external screen is connected ("docked").

### 🐾 Desktop pets switch

The paw in the bar turns the desktop pets (Shisa, Chivo and Pav, separate projects in `~/<name>-pet/`) on and off. Off means the processes are closed, not hidden, so they use no RAM or CPU. They don't start at login any more. Pets that aren't installed are skipped. `pets-power on|off` does the same from a terminal.

### 📺 `mirror`: clone the screen to a TV

`bin/mirror` mirrors the laptop onto an external screen and adapts to it:

- the laptop **keeps its real resolution**; the TV runs at its own resolution (the largest it can show at 50 Hz or more, because many laptops only send 4K at 30 Hz over HDMI) and the picture is scaled to fit without stretching
- a **margin** so TVs that cut the edges (overscan) show everything: `MIRROR_UNDERSCAN=6` (top/bottom) and `MIRROR_UNDERSCAN_X=10` (left/right) in `~/.config/mirror.conf`, or `mirror -u 6 -x 10` to try values; `MIRROR_BOTTOM_PX=12` (or `mirror -b 12`) stretches the picture that many pixels further down if a black strip is left below it
- **sound follows the picture** to HDMI, and `mirror off` brings it back to the speakers (Bluetooth headphones are left alone)
- polybar is restarted so it fits the new screen size

`config/bspwm/display_watch.sh` runs from `bspwm/start`: it mirrors automatically when an HDMI/DP screen is plugged in, goes back to the laptop when it is unplugged, and restarts polybar if it ever dies. At login with no external screen it also moves the sound back to the speakers if PulseAudio was left on HDMI. `mirror status` shows what it would do without changing anything.

### 🎮 GameMode for every Steam game, automatically

`bin/steam-gamemode` (started by `bspwm/start`) turns [GameMode](https://github.com/FeralInteractive/gamemode) on as soon as a Steam game starts, native or Proton, and GameMode turns itself off when the game closes. No `gamemoderun %command%` in each game's launch options, and it works for games you install later. You get a notification when it switches.

`config/gamemode.ini` is tuned for laptops with integrated graphics: the CPU runs at full speed, unless the game is GPU-bound. Then the CPU drops to powersave so the iGPU gets more of the shared power budget, which means more FPS. The game also gets higher CPU and disk priority (nice -10).

For the priority boost your user needs to be in the `gamemode` group (log out and back in after):

```sh
sudo apt install gamemode libgamemode0:i386
sudo groupadd -f gamemode && sudo usermod -aG gamemode "$USER"
```

### 🪶 Lite picom

`picom-lite.conf` (in `config/picom/` and the Christmas edition) keeps the round corners, transparency and soft shadows but drops the glass blur, which is the costliest effect on integrated GPUs, shortens the fades and lets fullscreen games skip the compositor for more FPS. To use it, change the picom line in `bspwm/start` to `picom --config $HOME/.config/picom/picom-lite.conf`.

## Install

Dependencies (Debian/Kali names):

```sh
sudo apt install bspwm sxhkd polybar picom rofi dunst kitty feh mpv \
  maim xclip pamixer brightnessctl slock libnotify-bin fonts-firacode \
  fonts-noto-color-emoji jq pulseaudio-utils gamemode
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
| `super + ctrl + s` | toggle server mode (lid closed keeps running) |
| `Print` / `shift + Print` | screenshot screen / region to clipboard |
| `super + Escape` | restart bspwm |
| `alt + shift + Escape` | reload sxhkd |
| `super + alt + Escape` | quit bspwm |

See `config/sxhkd/sxhkdrc` for the full list.

## Credits

- Started from the **bspwn** dotfiles (GPL-2.0), then restyled into Frutiger Aero. The Claude Code indicator and server mode are modeled on bspwn's, and its "done" ding is bspwn's `toaster.mp3` converted to Ogg ([rippsec/bspwn](https://github.com/rippsec/bspwn), GPL-2.0).
- Font: [Selawik](https://github.com/microsoft/Selawik) by Microsoft (SIL OFL 1.1), downloaded by the installer rather than bundled.
- Wallpaper and startup sounds are internet finds; all rights belong to their original creators. The wallpaper was upscaled 4x with [Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN).
- Falling snow by [xsnow](https://www.ratrabbit.nl/ratrabbit/xsnow/).

## License

GPL-2.0, see [LICENSE](LICENSE).
