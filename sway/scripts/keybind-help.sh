#!/usr/bin/env bash
# Show a searchable list of Sway keybindings in rofi.
# Parses the active config (main + config.d/*) for `bindsym` lines.

set -euo pipefail

CONFIG_DIR="$HOME/.config/sway"
MAIN="$CONFIG_DIR/config"

# Gather all bindsym lines from the main config and any included files.
{
    [ -f "$MAIN" ] && cat "$MAIN"
    for f in "$CONFIG_DIR"/config.d/*; do [ -f "$f" ] && cat "$f"; done
} 2>/dev/null \
    | grep -E '^\s*bindsym' \
    | sed -E '
        s/^\s*bindsym\s+//;            # drop the bindsym keyword
        s/--(locked|whole-window|release|no-warn|to-code|input-device=[^ ]+)\s+//g;  # drop flags
        s/\$mod/Super/g;               # $mod -> Super
        s/\bMod4\b/Super/g;
        s/\bMod1\b/Alt/g;
    ' \
    | awk '{
        key=$1;
        $1="";
        sub(/^ /,"");
        printf "%-28s  %s\n", key, $0;
    }' \
    | sort -u \
    | rofi -dmenu -i -p "Keybinds" \
        -font "JetBrainsMono Nerd Font 12" \
        -theme-str 'window { width: 90%; height: 85%; }' \
        -theme-str 'listview { lines: 30; columns: 1; scrollbar: true; }' \
        -theme-str 'element-text { horizontal-align: 0; }' \
        >/dev/null
