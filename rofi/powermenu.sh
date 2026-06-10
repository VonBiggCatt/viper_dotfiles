#!/usr/bin/env bash

theme="$HOME/.config/rofi/config.rasi"

chosen=$(echo -e "Lock\nLogout\nSuspend\nReboot\nShutdown" | rofi -dmenu -i -theme "$theme" -p "Power")

case "$chosen" in
    Lock)
        swaylock
        ;;
    Logout)
        swaymsg exit
        ;;
    Suspend)
        swaylock & sleep 1 && systemctl suspend
        ;;
    Reboot)
        systemctl reboot
        ;;
    Shutdown)
        systemctl poweroff
        ;;
esac
