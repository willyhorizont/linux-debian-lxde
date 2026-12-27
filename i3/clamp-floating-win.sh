#!/bin/bash

SCRIPT_NAME="clamp-floating-win.sh"

if ! command -v jq >/dev/null 2>&1; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Error: missing dependencies [jq]"
    exit 1
fi

WIN_INFO=$(i3-msg -t get_tree | jq -r '.. | objects | select(.focused == true) | "\(.floating) \(.rect.width) \(.rect.height)"' | head -n 1)

read -r FLOATING_STATE WIN_W WIN_H <<< "$WIN_INFO"

if [[ "$FLOATING_STATE" != "user_on" && "$FLOATING_STATE" != "auto_on" ]]; then
    exit 0
fi

WS_INFO=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused == true) | "\(.rect.width) \(.rect.height)"' | head -n 1)

read -r SCR_W SCR_H <<< "$WS_INFO"
[ -z "$SCR_W" ] || [ -z "$SCR_H" ] && exit 0

MAX_W=$((SCR_W * 96 / 100))
MAX_H=$((SCR_H * 92 / 100))

if [ "${WIN_W:-0}" -gt "$MAX_W" ]; then
    i3-msg "resize set width ${MAX_W} px" >/dev/null
fi

if [ "${WIN_H:-0}" -gt "$MAX_H" ]; then
    i3-msg "resize set height ${MAX_H} px" >/dev/null
fi

i3-msg "move position center" >/dev/null
