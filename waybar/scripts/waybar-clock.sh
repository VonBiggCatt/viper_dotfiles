#!/usr/bin/env bash
# waybar custom/clock: lowercase time+date in the bar, month calendar on hover.

text=$(date +'%-I:%M %p %A, %b %d' | awk '{print tolower($0)}')

# Monthly calendar; underline+bold today. \b...\b keeps it from matching the
# digit inside multi-digit days (e.g. today=1 won't hit 10/11/21/31).
today=$(date +%-d)
cal_out=$(cal | sed -E "s/\b${today}\b/<u><b>&<\/b><\/u>/")

# <tt> = monospace so the calendar columns line up regardless of the bar font.
tooltip="<tt>${cal_out}</tt>"

jq -cn --arg text "$text" --arg tooltip "$tooltip" '{text: $text, tooltip: $tooltip}'
