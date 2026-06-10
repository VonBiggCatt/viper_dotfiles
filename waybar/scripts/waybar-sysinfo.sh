#!/usr/bin/env bash

cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2)}')
mem_used=$(free -h | awk '/^Mem:/ {print $3}')
mem_total=$(free -h | awk '/^Mem:/ {print $2}')
disk=$(df -h / | awk 'NR==2 {print $5}')
uptime=$(uptime -p | sed 's/up //')

# trim the trailing "i" from free -h units (3.9Gi -> 3.9G) for a compact inline label
mem_short=${mem_used%i}

tooltip="cpu: ${cpu}%  |  mem: ${mem_used}/${mem_total}  |  disk: ${disk}  |  up: ${uptime}"

text="<span color='#49454e'>| </span><span color='#cec2db'>cpu</span> <span color='#958e99'>${cpu}%</span> <span color='#cec2db'>mem</span> <span color='#958e99'>${mem_short}</span>"

printf '{"text": "%s", "tooltip": "%s"}\n' "$text" "$tooltip"
