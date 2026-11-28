#!/usr/bin/env bash
# wofi app launcher that shows the busy cursor while the chosen app starts.
cmd=$(wofi --show drun -Ddrun-print_command=true) || exit 0
cmd=$(printf '%s' "$cmd" | sed -E 's/ ?%[fFuUdDnNickvm]//g')
[ -n "$cmd" ] || exit 0
# Detached so the menu toggle in wofi/launch.sh can't kill it mid-launch.
setsid -f "$HOME/.config/hypr/scripts/launch-busy.sh" sh -c "$cmd"
