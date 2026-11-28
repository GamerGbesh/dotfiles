#!/usr/bin/env bash
# Windows-style "app starting" cursor for Hyprland.
# Usage: launch-busy.sh <command> [args...]
# Shows the busy cursor until a new window opens (or TIMEOUT seconds pass).

THEME="${XCURSOR_THEME:-Bibata-Modern-Ice}"
SIZE="${XCURSOR_SIZE:-24}"
BUSY="Bibata-Modern-Ice-Busy"
TIMEOUT="${LAUNCH_BUSY_TIMEOUT:-10}"
SOCK="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
LOCK="$XDG_RUNTIME_DIR/launch-busy.count"

[ $# -eq 0 ] && exit 1

restore() {
    # Only restore when the last pending launch finishes (handles overlapping launches).
    local n
    n=$(( $(cat "$LOCK" 2>/dev/null || echo 1) - 1 ))
    if [ "$n" -le 0 ]; then
        rm -f "$LOCK"
        hyprctl setcursor "$THEME" "$SIZE" >/dev/null
    else
        echo "$n" > "$LOCK"
    fi
}

echo $(( $(cat "$LOCK" 2>/dev/null || echo 0) + 1 )) > "$LOCK"
hyprctl setcursor "$BUSY" "$SIZE" >/dev/null

# Start listening before launching so we don't miss a fast window.
coproc EV { timeout "$TIMEOUT" socat -u "UNIX-CONNECT:$SOCK" - ; }
setsid -f "$@" >/dev/null 2>&1

while IFS= read -r line <&"${EV[0]}"; do
    case "$line" in openwindow\>\>*) break ;; esac
done
kill "$EV_PID" 2>/dev/null
restore
