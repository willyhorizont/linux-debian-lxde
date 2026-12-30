#!/bin/bash

SCRIPT_NAME="dmn-auto-tiling.sh"

case "$DESKTOP_SESSION" in
    *)
        # LXDE|openbox or any EWMH compliant WM
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool || exit 1
        ;;
esac

kb=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --kb)
            kb="$2"
            shift 2
            ;;
        *)
            shift
            ;;
    esac
done

if [ -z "$kb" ]; then
    kb="ctrl+super+t"
fi

(
    xprop -root -spy _NET_CLIENT_LIST &
    xprop -root -spy _NET_CURRENT_DESKTOP &
    xprop -root -spy _NET_NUMBER_OF_DESKTOPS &
    wait
) | while read -r line; do
    xdotool key "$kb"
done
