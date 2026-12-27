#!/bin/bash

SCRIPT_NAME="get-title-bar-height.sh"

if ! command -v jq >/dev/null 2>&1; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Error: missing dependencies [jq]"
    exit 1
fi

i3-msg -t get_tree | jq '.. | objects | select(.focused == true) | .deco_rect.height'
