#!/usr/bin/env bash
# Launch the newest TaskManagerOG AppImage so updates don't break the keybind.
app=$(ls -1v "$HOME"/Applications/TaskManagerOG-*.AppImage 2>/dev/null | tail -n1)
[ -n "$app" ] || { notify-send "TMOG" "No TaskManagerOG AppImage in ~/Applications"; exit 1; }
exec "$app" "$@"
