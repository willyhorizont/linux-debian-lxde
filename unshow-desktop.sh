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

CUR_ACTV_WID_HEX=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $NF}')

DESKTOP_MANAGER_FILE="$HOME/willyhorizont.github.io/.config/desktop-manager.sh"
DESKTOP_MANAGER=$(awk '{sub(/#.*/, ""); gsub(/^[[:space:]]+|[[:space:]]+$/, ""); if ($0 != "") {print; exit}}' "$DESKTOP_MANAGER_FILE" 2>/dev/null)
[ -z "$DESKTOP_MANAGER" ] && DESKTOP_MANAGER="xfdesktop"
case "$DESKTOP_MANAGER" in
    "nemo-desktop")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "nemo-desktop.Nemo-desktop" && $9 == "Desktop" {print $1}')
        ;;
    "caja --force-desktop --no-default-window"|"caja --force-desktop")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "desktop_window.Caja" && $9 == "Desktop" {print $1}')
        ;;
    "pcmanfm --desktop")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "pcmanfm.Pcmanfm" && $9 == "pcmanfm" {print $1}')
        ;;
    *)
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "xfdesktop.Xfdesktop" && $9 == "Desktop" {print $1}')
        ;;
esac

if false ||
    { [ -n "$DESKTOP_WID_HEX" ] && [ "$CUR_ACTV_WID_HEX" = "$DESKTOP_WID_HEX" ]; } ||
    xprop -root _NET_SHOWING_DESKTOP 2>/dev/null | grep -q "= 1" ||
    xprop -id "$CUR_ACTV_WID_HEX" _NET_WM_WINDOW_TYPE 2>/dev/null | grep -q "_NET_WM_WINDOW_TYPE_DESKTOP" ||
    false; then
    xdotool key ctrl+super+d
fi
