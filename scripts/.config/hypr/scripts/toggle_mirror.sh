#!/bin/bash
# Toggle external displays between mirroring the laptop screen and extending it.

LAPTOP="eDP-1"
MONITORS=$(hyprctl monitors all -j)

mapfile -t EXTERNAL < <(jq -r --arg l "$LAPTOP" '.[] | select(.name != $l) | .name' <<<"$MONITORS")

if [[ ${#EXTERNAL[@]} -eq 0 ]]; then
	notify-send "Display" "No external display connected"
	exit 0
fi

if jq -e 'any(.[]; .mirrorOf != "none")' <<<"$MONITORS" >/dev/null; then
	# Reloading restores the layout from monitors.lua
	hyprctl reload
	notify-send "Display" "Extended"
else
	for out in "${EXTERNAL[@]}"; do
		hyprctl eval "hl.monitor({ output = \"$out\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"$LAPTOP\" })"
	done
	notify-send "Display" "Mirroring laptop screen"
fi
