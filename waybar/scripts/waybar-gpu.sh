#!/usr/bin/env bash
# AMD GPU stats for waybar: usage, VRAM, temperature.
# Resolves the amdgpu card dynamically so it survives card/hwmon renumbering.

dev=""
for d in /sys/class/drm/card[0-9]*/device; do
    [ -r "$d/gpu_busy_percent" ] || continue
    for h in "$d"/hwmon/hwmon*/; do
        [ -r "${h}name" ] || continue
        if [ "$(cat "${h}name")" = "amdgpu" ]; then
            dev="$d"
            hwmon="$h"
            break 2
        fi
    done
done

if [ -z "$dev" ]; then
    printf '{"text": "", "tooltip": "no amdgpu device found"}\n'
    exit 0
fi

usage=$(cat "$dev/gpu_busy_percent" 2>/dev/null)
vram_used_b=$(cat "$dev/mem_info_vram_used" 2>/dev/null)
vram_total_b=$(cat "$dev/mem_info_vram_total" 2>/dev/null)
temp_m=$(cat "${hwmon}temp1_input" 2>/dev/null)

# bytes -> GiB with one decimal
gib() { awk -v b="$1" 'BEGIN { printf "%.1f", b / 1073741824 }'; }
vram_used=$(gib "${vram_used_b:-0}")
vram_total=$(gib "${vram_total_b:-0}")
temp=$(( ${temp_m:-0} / 1000 ))

tooltip="gpu: ${usage}%  |  vram: ${vram_used}/${vram_total} GiB  |  temp: ${temp}°C"

text="<span color='#49454e'>| </span><span color='#cec2db'>gpu</span> <span color='#958e99'>${usage}%</span> <span color='#cec2db'>vram</span> <span color='#958e99'>${vram_used}G</span> <span color='#cec2db'>temp</span> <span color='#958e99'>${temp}°C</span>"

printf '{"text": "%s", "tooltip": "%s"}\n' "$text" "$tooltip"
