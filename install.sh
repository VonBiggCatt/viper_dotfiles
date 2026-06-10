#!/usr/bin/env bash
set -euo pipefail

# ╔═══════════════════════════════════════════════════════════╗
# ║              Sway WM Dotfiles Installer                   ║
# ║     Converted from yugg755i/dotfiles (Hyprland)           ║
# ╚═══════════════════════════════════════════════════════════╝

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

info() { echo -e "${CYAN}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# ══════════════════════════════════════════════════════════════
#  Phase 1: Dependency Check
# ══════════════════════════════════════════════════════════════

echo -e "\n${BOLD}═══ Phase 1: Checking Dependencies ═══${NC}\n"

# Required pacman packages
PACMAN_REQUIRED=(
  sway
  swaybg
  swayidle
  waybar
  gsimplecal
  kitty
  mpd
  brightnessctl
  playerctl
  wl-clipboard
  grim
  slurp
  jq
  python
  mpv
  network-manager-applet
  papirus-icon-theme
  pipewire
  wireplumber
  wiremix
  polkit-gnome
  mpc
  gnome-themes-extra
)

# Optional pacman packages
PACMAN_OPTIONAL=(
  btop
  zathura
  micro
  fastfetch
  nemo
  numlockx
  qalculate-gtk
)

# AUR packages (required)
AUR_REQUIRED=(
  swaylock-effects
  swaync
  rofi-wayland
  swayosd-git
  ttf-jetbrains-mono-nerd
  bibata-cursor-theme
  cliphist
  matugen-bin
)

# AUR packages (optional)
AUR_OPTIONAL=(
  rmpc
  zen-browser-bin
  yazi
  mpd-mpris
  mpvpaper
  impala
  bluetui
)

# Detect AUR helper
AUR_HELPER=""
if command -v yay &>/dev/null; then
  AUR_HELPER="yay"
elif command -v paru &>/dev/null; then
  AUR_HELPER="paru"
fi

# Check which packages are missing
check_packages() {
  local -n pkgs=$1
  local missing=()
  for pkg in "${pkgs[@]}"; do
    if ! pacman -Qi "$pkg" &>/dev/null; then
      missing+=("$pkg")
    fi
  done
  echo "${missing[@]}"
}

MISSING_PACMAN_REQ=$(check_packages PACMAN_REQUIRED)
MISSING_PACMAN_OPT=$(check_packages PACMAN_OPTIONAL)
MISSING_AUR_REQ=$(check_packages AUR_REQUIRED)
MISSING_AUR_OPT=$(check_packages AUR_OPTIONAL)

# Report findings
if [ -z "$MISSING_PACMAN_REQ" ] && [ -z "$MISSING_AUR_REQ" ]; then
  success "All required packages are installed!"
else
  if [ -n "$MISSING_PACMAN_REQ" ]; then
    warn "Missing required pacman packages:"
    echo -e "  ${YELLOW}$MISSING_PACMAN_REQ${NC}"
  fi
  if [ -n "$MISSING_AUR_REQ" ]; then
    warn "Missing required AUR packages:"
    echo -e "  ${YELLOW}$MISSING_AUR_REQ${NC}"
  fi
fi

if [ -n "$MISSING_PACMAN_OPT" ]; then
  info "Missing optional pacman packages (not critical):"
  echo -e "  $MISSING_PACMAN_OPT"
fi
if [ -n "$MISSING_AUR_OPT" ]; then
  info "Missing optional AUR packages (not critical):"
  echo -e "  $MISSING_AUR_OPT"
fi

# Install missing required packages
if [ -n "$MISSING_PACMAN_REQ" ]; then
  echo ""
  read -rp "Install missing required pacman packages? [Y/n] " ans
  if [[ "${ans,,}" != "n" ]]; then
    # shellcheck disable=SC2086
    sudo pacman -S --needed $MISSING_PACMAN_REQ
    success "Required pacman packages installed"
  else
    warn "Skipping required pacman packages — some features may not work"
  fi
fi

if [ -n "$MISSING_AUR_REQ" ]; then
  if [ -z "$AUR_HELPER" ]; then
    error "No AUR helper found (yay or paru). Install one first:"
    echo "  sudo pacman -S --needed git base-devel"
    echo "  git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si"
    warn "Skipping AUR packages"
  else
    echo ""
    read -rp "Install missing required AUR packages with $AUR_HELPER? [Y/n] " ans
    if [[ "${ans,,}" != "n" ]]; then
      # shellcheck disable=SC2086
      $AUR_HELPER -S --needed $MISSING_AUR_REQ
      success "Required AUR packages installed"
    else
      warn "Skipping required AUR packages — some features may not work"
    fi
  fi
fi

# Optional packages
if [ -n "$MISSING_PACMAN_OPT" ]; then
  echo ""
  read -rp "Install optional pacman packages? [y/N] " ans
  if [[ "${ans,,}" == "y" ]]; then
    # shellcheck disable=SC2086
    sudo pacman -S --needed $MISSING_PACMAN_OPT
    success "Optional pacman packages installed"
  fi
fi

if [ -n "$MISSING_AUR_OPT" ] && [ -n "$AUR_HELPER" ]; then
  echo ""
  read -rp "Install optional AUR packages? [y/N] " ans
  if [[ "${ans,,}" == "y" ]]; then
    # shellcheck disable=SC2086
    $AUR_HELPER -S --needed $MISSING_AUR_OPT
    success "Optional AUR packages installed"
  fi
fi

# ══════════════════════════════════════════════════════════════
#  Phase 2: Backup Existing Configs
# ══════════════════════════════════════════════════════════════

echo -e "\n${BOLD}═══ Phase 2: Backing Up Existing Configs ═══${NC}\n"

CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config-backup-$TIMESTAMP"

CONFIGS_TO_DEPLOY=(
  sway
  waybar
  rofi
  swaylock
  swaync
  kitty
  matugen
  mpd
  rmpc
  swayosd
  yazi
  scripts
  gtk-3.0
  gtk-4.0
  gtkrc
  gtkrc-2.0
)

backed_up=false
for dir in "${CONFIGS_TO_DEPLOY[@]}"; do
  if [ -d "$CONFIG_DIR/$dir" ] || [ -f "$CONFIG_DIR/$dir" ]; then
    if [ "$backed_up" = false ]; then
      mkdir -p "$BACKUP_DIR"
      backed_up=true
    fi
    cp -r "$CONFIG_DIR/$dir" "$BACKUP_DIR/$dir"
    info "Backed up $dir → $BACKUP_DIR/$dir"
  fi
done

# Back up home-dir files that Phase 4 modifies but that live outside ~/.config
HOME_FILES_TO_BACKUP=(
  "$HOME/.gtkrc-2.0"
)
for f in "${HOME_FILES_TO_BACKUP[@]}"; do
  if [ -f "$f" ]; then
    if [ "$backed_up" = false ]; then
      mkdir -p "$BACKUP_DIR"
      backed_up=true
    fi
    mkdir -p "$BACKUP_DIR/home"
    cp "$f" "$BACKUP_DIR/home/$(basename "$f")"
    info "Backed up $(basename "$f") → $BACKUP_DIR/home/$(basename "$f")"
  fi
done

if [ "$backed_up" = true ]; then
  success "Backups saved to $BACKUP_DIR"
else
  info "No existing configs found — nothing to back up"
fi

# ══════════════════════════════════════════════════════════════
#  Phase 3: Deploy Config Files
# ══════════════════════════════════════════════════════════════

echo -e "\n${BOLD}═══ Phase 3: Deploying Config Files ═══${NC}\n"

# Ensure ~/.config exists (may be absent on a fresh install)
mkdir -p "$CONFIG_DIR"

for dir in "${CONFIGS_TO_DEPLOY[@]}"; do
  src="$SCRIPT_DIR/$dir"
  dest="$CONFIG_DIR/$dir"

  if [ -d "$src" ]; then
    # Remove existing and copy fresh
    rm -rf "$dest"
    cp -r "$src" "$dest"
    success "Deployed $dir → $dest"
  elif [ -f "$src" ]; then
    cp "$src" "$dest"
    success "Deployed $dir → $dest"
  else
    warn "Source not found: $src — skipping"
  fi
done

# ══════════════════════════════════════════════════════════════
#  Phase 4: Post-Install Setup
# ══════════════════════════════════════════════════════════════

echo -e "\n${BOLD}═══ Phase 4: Post-Install Setup ═══${NC}\n"

# Create mood/ambience directories
for mood in forest rain night dawn fog; do
  mkdir -p "$CONFIG_DIR/sway/ambience/$mood"
done
success "Created ambience directories for all 5 moods"

# Create modes directory with default mode
mkdir -p "$CONFIG_DIR/sway/modes/walls"
echo "forest" >"$CONFIG_DIR/sway/modes/current_mode"
success "Set default mood to 'forest'"

# Create MPD directories
mkdir -p "$CONFIG_DIR/mpd/playlists"
mkdir -p "$HOME/Music"
success "Created MPD directories"

# Create Screenshots directory
mkdir -p "$HOME/Pictures/Screenshots"
mkdir -p "$HOME/Pictures/Wallpapers"
success "Created Screenshots and Wallpapers directories"

# Create micro colorscheme directory
mkdir -p "$CONFIG_DIR/micro/colorschemes"
success "Created micro theme directory"

# Create lyrics cache directory
mkdir -p "$HOME/.cache/mpd-lyrics"
success "Created lyrics cache directory"

# ── Dark mode: GTK ───────────────────────────────────────────
# GTK2 apps read ~/.gtkrc-2.0 (home dir, outside ~/.config)
if [ -f "$SCRIPT_DIR/home-gtkrc-2.0" ]; then
  cp "$SCRIPT_DIR/home-gtkrc-2.0" "$HOME/.gtkrc-2.0"
  success "Deployed ~/.gtkrc-2.0 (GTK2 dark theme)"
fi

# libadwaita / GTK4 apps read dark mode from gsettings, not settings.ini
if command -v gsettings &>/dev/null; then
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null
  gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null
  gsettings set org.gnome.desktop.interface icon-theme 'Newaita-reborn-gray-dark' 2>/dev/null
  gsettings set org.gnome.desktop.interface cursor-theme 'Future-cursors' 2>/dev/null
  gsettings set org.gnome.desktop.interface cursor-size 24 2>/dev/null
  success "Applied dark color-scheme via gsettings (GTK4/libadwaita)"
else
  warn "gsettings not found — GTK4/libadwaita apps may start in light mode"
fi

# Set executable permissions on all scripts
find "$CONFIG_DIR/sway/scripts" -name "*.sh" -exec chmod +x {} \; 2>/dev/null
find "$CONFIG_DIR/waybar/scripts" -name "*.sh" -exec chmod +x {} \; 2>/dev/null
find "$CONFIG_DIR/waybar/scripts" -name "*.py" -exec chmod +x {} \; 2>/dev/null
find "$CONFIG_DIR/rofi" -name "*.sh" -exec chmod +x {} \; 2>/dev/null
find "$CONFIG_DIR/scripts" -name "*.sh" -exec chmod +x {} \; 2>/dev/null
find "$CONFIG_DIR/rmpc" -name "*.sh" -exec chmod +x {} \; 2>/dev/null
chmod +x "$CONFIG_DIR/rmpc/notify" 2>/dev/null
success "Set executable permissions on all scripts"

# Create a default wallpaper symlink if none exists
if [ ! -L "$CONFIG_DIR/sway/current_wallpaper" ] && [ ! -f "$CONFIG_DIR/sway/current_wallpaper" ]; then
  # Check if there are any wallpapers in the walls directory
  WALL=$(find "$CONFIG_DIR/sway/modes/walls" -type f 2>/dev/null | head -1)
  if [ -n "$WALL" ]; then
    ln -sf "$WALL" "$CONFIG_DIR/sway/current_wallpaper"
    success "Set default wallpaper symlink"
  else
    warn "No wallpaper files found in ~/.config/sway/modes/walls/"
    info "Add wallpaper images named forest.jpg, rain.jpg, night.jpg, dawn.jpg, fog.jpg"
    # Create a placeholder so swaybg doesn't error
    touch "$CONFIG_DIR/sway/current_wallpaper"
  fi
fi

# Run initial Matugen color generation if matugen is installed and wallpaper exists
if command -v matugen &>/dev/null; then
  WALLPAPER=$(readlink -f "$CONFIG_DIR/sway/current_wallpaper" 2>/dev/null)
  if [ -n "$WALLPAPER" ] && [ -f "$WALLPAPER" ]; then
    info "Running initial Matugen color generation (post_hooks may fail since Sway isn't running yet — that's OK)..."
    timeout 10 matugen image "$WALLPAPER" -m dark -t scheme-neutral --prefer darkness --continue-on-error -q 2>/dev/null
    if [ $? -eq 0 ]; then
      success "Initial color scheme generated"
    else
      warn "Matugen timed out or errored (post_hooks need Sway running) — colors will regenerate on first mood switch"
    fi
  else
    info "No wallpaper set yet — Matugen will run when you pick a mood or wallpaper"
  fi
else
  warn "Matugen not installed — color generation will not work"
fi

# ══════════════════════════════════════════════════════════════
#  Summary
# ══════════════════════════════════════════════════════════════

echo -e "\n${BOLD}═══════════════════════════════════════════${NC}"
echo -e "${GREEN}${BOLD}  Installation Complete!${NC}"
echo -e "${BOLD}═══════════════════════════════════════════${NC}\n"

echo -e "  ${CYAN}Deployed configs:${NC}"
for dir in "${CONFIGS_TO_DEPLOY[@]}"; do
  echo -e "    ~/.config/$dir"
done

echo -e "\n  ${CYAN}Manual steps remaining:${NC}"
echo -e "    1. Add wallpaper images to ${YELLOW}~/.config/sway/modes/walls/${NC}"
echo -e "       Name them: forest.jpg, rain.jpg, night.jpg, dawn.jpg, fog.jpg"
echo -e "    2. Add ambient sound MP3s to ${YELLOW}~/.config/sway/ambience/<mood>/${NC}"
echo -e "    3. Add your music to ${YELLOW}~/Music/${NC} for MPD"
echo -e "    4. Add general wallpapers to ${YELLOW}~/Pictures/Wallpapers/${NC}"
echo -e "    5. Adjust ${YELLOW}~/.config/sway/config.d/outputs${NC} for your monitor setup"
echo -e "    6. Adjust ${YELLOW}~/.config/waybar/config.jsonc${NC} temperature hwmon path"
echo -e "       Run: ${YELLOW}ls /sys/class/hwmon/*/temp1_input${NC} to find yours"
echo -e "    7. Install the icon + cursor themes (referenced by the dark theme,"
echo -e "       third-party so not auto-installed):"
echo -e "       ${YELLOW}Newaita-reborn${NC} icon theme → /usr/share/icons or ~/.local/share/icons"
echo -e "       ${YELLOW}Future-cursors${NC} cursor theme → ~/.icons/Future-cursors"
echo -e "       Without them, icons/cursor fall back to defaults (dark mode still works)."

if [ "$backed_up" = true ]; then
  echo -e "\n  ${CYAN}Backups:${NC} $BACKUP_DIR"
fi

echo -e "\n  ${CYAN}Start Sway:${NC} Log out and select 'Sway' from your display manager,"
echo -e "  or run ${YELLOW}sway${NC} from a TTY.\n"
