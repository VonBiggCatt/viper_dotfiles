#!/usr/bin/env bash
export PATH="$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

WALL_DIR="$HOME/Pictures/Wallpapers"

# Pick wallpaper with thumbnails
SELECTED=$(
  find "$WALL_DIR" -type f \
    \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" -o -iname "*.webp" -o -iname "*.gif" \) |
  while read -r img; do
    name="$(basename "$img")"
    printf "%s\0icon\x1f%s\n" "$name" "$img"
  done |
  rofi -dmenu -i -p "" -show-icons \
       -config "$HOME/.config/rofi/config-wallpaper.rasi"
)

[ -z "$SELECTED" ] && exit 0

SELECTED_PATH="$WALL_DIR/$SELECTED"

# Guard: if the selected path isn't a real file, bail loudly instead of
# silently skipping the recolor (leaves old colors in place).
if [ ! -f "$SELECTED_PATH" ]; then
    notify-send "Wallpaper error" "File not found: $SELECTED_PATH"
    exit 1
fi

# Set wallpaper with swaybg
pkill swaybg || true
swaybg -i "$SELECTED_PATH" -m fill &
disown

# Update symlink for matugen
ln -sf "$SELECTED_PATH" ~/.config/sway/current_wallpaper

# Wait for wallpaper to finish setting before running matugen
sleep 0.5

# Run matugen — use static image even if gif
if [[ "$SELECTED_PATH" == *.gif ]]; then
    # Extract first frame for matugen
    TMPIMG="/tmp/matugen-preview.png"
    ffmpeg -y -i "$SELECTED_PATH" -frames:v 1 "$TMPIMG" 2>/dev/null
    matugen image "$TMPIMG" -m dark -t scheme-expressive --prefer value
else
    matugen image "$SELECTED_PATH" -m dark -t scheme-expressive --prefer darkness
fi
[ "$?" -ne 0 ] && notify-send "matugen failed" "Colors were not regenerated"

# Reload sway to pick up new colors
swaymsg reload

# Ensure waybar is running; matugen's SIGUSR2 post-hook reloads its colors live,
# so a full kill/restart is unnecessary (and racey across rapid wallpaper changes).
pgrep -x waybar >/dev/null || { waybar >/dev/null 2>&1 & disown; }
bash ~/.config/scripts/generate-micro-theme.sh
