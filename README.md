# Sway Dotfiles

A complete [Sway](https://swaywm.org/) desktop setup with **dynamic, wallpaper-based theming** — pick a wallpaper (or a "mood") and [Matugen](https://github.com/InioX/matugen) recolors the whole desktop (bar, launcher, terminal, notifications, lock screen, file manager, music player) to match.

> Converted from [yugg755i/dotfiles](https://github.com/yugg755i/dotfiles) (originally Hyprland) to Sway.

## Features

- **Dynamic theming** — Matugen generates a Material You color scheme from your wallpaper and applies it everywhere via templates.
- **Mood system** — switch between ambience presets (`forest`, `rain`, `night`, `dawn`, `fog`), each with its own wallpaper and optional ambient soundscape.
- **Waybar** status bar with custom modules (GPU, lyrics, audio, calendar).
- **Rofi** menus for app launch, wallpaper picker, power menu, and power-mode switching.
- **Music** via MPD + [rmpc](https://github.com/mierak/rmpc), with synced-lyrics support.
- Lock screen (swaylock-effects), notifications (SwayNC), on-screen display (SwayOSD), and a [yazi](https://github.com/sxyazi/yazi) file manager — all themed to match.

## Components

| Tool | Purpose |
|------|---------|
| `sway` | Window manager / compositor |
| `waybar` | Status bar |
| `rofi` | App launcher & menus |
| `nemo` | File manager |
| `kitty` | Terminal |
| `swaync` | Notification daemon |
| `swayosd` | Volume/brightness OSD |
| `swaylock` | Lock screen |
| `matugen` | Wallpaper → color scheme generator |
| `mpd` + `rmpc` | Music server & TUI client |
| `yazi` | Terminal file manager |

## Install

```bash
git clone https://github.com/vonbiggcatt/viper_dotfiles.git
cd viper_dotfiles
./install.sh
```

The installer will:

1. Check for required/optional packages (pacman + AUR) and offer to install the missing ones.
2. Back up any existing configs to `~/.config-backup-<timestamp>/`.
3. Deploy everything into `~/.config/`.
4. Set up dark-mode GTK theming, ambience/mood directories, and run an initial Matugen pass.

> **Arch-based distros only.** The installer uses `pacman` and an AUR helper (`yay`/`paru`).

## Key bindings

`Mod` = **Super** (Windows key).

| Keys | Action |
|------|--------|
| `Mod` + `Return` | Terminal |
| `Mod` + `D` | App launcher (rofi) |
| `Mod` + `E` | File manager |
| `Mod` + `W` | Browser |
| `Mod` + `M` | Music player (rmpc) |
| `Mod` + `V` | Clipboard history |
| `Mod` + `Shift` + `A` | Cycle mood/ambience |
| `Mod` + `Shift` + `S` | Wallpaper picker |
| `Mod` + `X` | Power menu |
| `Mod` + `Shift` + `T` | Keybinding cheatsheet |
| `Print` | Screenshot (region) |
| `Shift` + `Print` | Screenshot (full) |

## After installing

A few things aren't bundled and need your own files/tweaks:

1. **Wallpapers** — drop images into `~/.config/sway/modes/walls/` named `forest.jpg`, `rain.jpg`, `night.jpg`, `dawn.jpg`, `fog.jpg`.
2. **Ambient sounds** (optional) — add MP3s under `~/.config/sway/ambience/<mood>/`.
3. **Music** — point MPD/rmpc at your library. The configs default to `~/Music`; edit `~/.config/mpd/mpd.conf` and `~/.config/rmpc/config.ron` if yours lives elsewhere.
4. **Monitors** — adjust `~/.config/sway/config.d/outputs` for your displays (`swaymsg -t get_outputs`).
5. **Waybar temperature** — set the correct `hwmon` path in `~/.config/waybar/config.jsonc` (`ls /sys/class/hwmon/*/temp1_input`).
6. **Icon & cursor themes** — install `Newaita-reborn` (icons) and `Future-cursors` if you want the exact look; otherwise sensible defaults are used.

## License

Configuration files — use, fork, and adapt freely. Credit to [yugg755i/dotfiles](https://github.com/yugg755i/dotfiles) for the original Hyprland setup these were based on.
