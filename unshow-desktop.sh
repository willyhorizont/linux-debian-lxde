#!/bin/bash

SCRIPT_NAME="unshow-desktop.sh"

case "$DESKTOP_SESSION" in
    LXDE|openbox)
        ;;
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Unsupported DESKTOP_SESSION: [$DESKTOP_SESSION]"
        exit 1
        ;;
    *)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Unsupported DESKTOP_SESSION: [$DESKTOP_SESSION]"
        exit 1
        ;;
esac

if ! command -v wmctrl >/dev/null 2>&1 || ! command -v xprop >/dev/null 2>&1 || ! command -v xdotool >/dev/null 2>&1; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Error: missing dependencies [wmctrl xprop xdotool]"
    exit 1
fi

cur_actv_wid_hex=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $NF}')
desktop_wid_hex=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "xfdesktop.Xfdesktop" && $9 == "Desktop" {print $1}')

if false ||
    { [ -n "$desktop_wid_hex" ] && [ "$cur_actv_wid_hex" = "$desktop_wid_hex" ]; } ||
    xprop -root _NET_SHOWING_DESKTOP 2>/dev/null | grep -q "= 1" ||
    xprop -id "$cur_actv_wid_hex" _NET_WM_WINDOW_TYPE 2>/dev/null | grep -q "_NET_WM_WINDOW_TYPE_DESKTOP" ||
    false; then
    xdotool key ctrl+super+d
fi
