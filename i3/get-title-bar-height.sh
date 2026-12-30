#!/bin/bash

SCRIPT_NAME="get-title-bar-height.sh"

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" jq || exit 1
        ;;
esac

i3-msg -t get_tree | jq '.. | objects | select(.focused == true) | .deco_rect.height'
