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
		# Match the laptop's resolution (closest refresh rate). A TV's "preferred"
		# mode can be lower, which makes the mirrored image blurry.
		mode=$(jq -r --arg l "$LAPTOP" --arg o "$out" '
			(.[] | select(.name == $l)) as $lap
			| [.[] | select(.name == $o) | .availableModes[]
				| capture("^(?<res>[0-9]+x[0-9]+)@(?<hz>[0-9.]+)")
				| select(.res == "\($lap.width)x\($lap.height)")]
			| min_by((.hz | tonumber) - $lap.refreshRate | fabs)
			| if . then "\(.res)@\(.hz)" else "preferred" end' <<<"$MONITORS")
		hyprctl eval "hl.monitor({ output = \"$out\", mode = \"$mode\", position = \"auto\", scale = 1, mirror = \"$LAPTOP\" })"
	done
	notify-send "Display" "Mirroring laptop screen"
fi
