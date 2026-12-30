#!/bin/bash

SCRIPT_NAME="toggle-desktop.sh"

"$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool || exit 1

toggle_desktop() {
    xdotool key ctrl+super+d
    # xdotool key ctrl+meta+d
    # xdotool key super+F3
}

ACTION="toggle"
case "$1" in
    --show)
        ACTION="show"
        ;;
    --unshow)
        ACTION="unshow"
        ;;
    --status)
        ACTION="status"
        ;;
    --on-active-window-change)
        ACTION="on-active-window-change"
        ;;
    "")
        ACTION="toggle"
        ;;
    *)
        echo "Usage: $SCRIPT_NAME [--show | --unshow | --status | --on-active-window-change]"
        exit 1
        ;;
esac

case "$DESKTOP_SESSION" in
    LXDE|openbox)
        ;;
    i3)
        case "$ACTION" in
            "toggle")
                toggle_desktop
                exit 0
                ;;
        esac
        "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Unsupported DESKTOP_SESSION: [$DESKTOP_SESSION]"
        exit 1
        ;;
    *)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Unsupported DESKTOP_SESSION: [$DESKTOP_SESSION]"
        exit 1
        ;;
esac

LOCK_FILE="/tmp/toggle-desktop.lock"
exec 200>"$LOCK_FILE"
flock -w 1 200 || exit 1

STATE_FILE="/tmp/is-showing-desktop.state"

# CUR_ACTV_WIN_ID_HEX=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $NF}')
CUR_ACTV_WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
CUR_ACTV_WIN_ID_HEX=$(printf "0x%08x" "$CUR_ACTV_WIN_ID_DEC" 2>/dev/null)

DESKTOP_MANAGER_FILE="$HOME/willyhorizont.github.io/.config/desktop-manager.sh"
DESKTOP_MANAGER=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$DESKTOP_MANAGER_FILE" 2>/dev/null)
[ -z "$DESKTOP_MANAGER" ] && DESKTOP_MANAGER=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$HOME/willyhorizont.github.io/linux-debian-lxde/desktop-manager.sh" 2>/dev/null)
case "$DESKTOP_MANAGER" in
    "nemo-desktop &")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "nemo-desktop.Nemo-desktop" && $9 == "Desktop" {print $1}')
        ;;
    "spacefm --desktop &")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "spacefm.Spacefm" && $9 == "spacefm" {print $1}')
        ;;
    "pcmanfm --desktop &")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "pcmanfm.Pcmanfm" && $9 == "pcmanfm" {print $1}')
        ;;
    "xfdesktop &")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "xfdesktop.Xfdesktop" && $9 == "Desktop" {print $1}')
        ;;
    "caja --force-desktop --no-default-window &")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "desktop_window.Caja" && $9 == "Desktop" {print $1}')
        ;;
    *)
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "nemo-desktop.Nemo-desktop" && $9 == "Desktop" {print $1}')
        ;;
esac

IS_SHOWING_DESKTOP=false
if { [ -n "$DESKTOP_WID_HEX" ] && [ "$CUR_ACTV_WIN_ID_HEX" = "$DESKTOP_WID_HEX" ]; } || xprop -id "$CUR_ACTV_WIN_ID_HEX" _NET_WM_WINDOW_TYPE 2>/dev/null | grep -q "_NET_WM_WINDOW_TYPE_DESKTOP" || xprop -root _NET_SHOWING_DESKTOP 2>/dev/null | grep -q "= 1"; then
    IS_SHOWING_DESKTOP=true
fi

restore_hidden_wins_in_cur_ws() {
    local cur_ws_i
    cur_ws_i=$(xdotool get_desktop 2>/dev/null)
    while read -r wid_hex; do
        [ -z "$wid_hex" ] && continue
        [ "$wid_hex" = "$DESKTOP_WID_HEX" ] && continue
        [ "$wid_hex" = "$CUR_ACTV_WIN_ID_HEX" ] && continue
        if xprop -id "$wid_hex" _NET_WM_STATE 2>/dev/null | grep -q "_NET_WM_STATE_HIDDEN"; then
            wmctrl -i -r "$wid_hex" -b remove,hidden >/dev/null 2>&1
        fi
    done < <("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" | awk -v ws="$cur_ws_i" '$2 == ws {print $1}')
}

case "$ACTION" in
    "toggle")
        if [ "$IS_SHOWING_DESKTOP" = true ]; then
            rm -f "$STATE_FILE"
        else
            touch "$STATE_FILE"
        fi
        toggle_desktop
        ;;
    "show")
        if [ "$IS_SHOWING_DESKTOP" = false ]; then
            touch "$STATE_FILE"
            toggle_desktop
        fi
        ;;
    "unshow")
        if [ "$IS_SHOWING_DESKTOP" = true ]; then
            rm -f "$STATE_FILE"
            toggle_desktop
        fi
        ;;
    "status")
        if [ "$IS_SHOWING_DESKTOP" = true ]; then
            echo "showing"
        else
            echo "unshowing"
        fi
        ;;
    "on-active-window-change")
        if [ "$IS_SHOWING_DESKTOP" = true ]; then
            touch "$STATE_FILE"
        elif [ -f "$STATE_FILE" ] && [ -n "$CUR_ACTV_WIN_ID_HEX" ]; then
            rm -f "$STATE_FILE"
            restore_hidden_wins_in_cur_ws
        fi
        ;;
esac
