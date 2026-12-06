#!/bin/bash

SCRIPT_NAME="unshow-desktop.sh"

case "$DESKTOP_SESSION" in
    LXDE|openbox)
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

LOCK_FILE="/tmp/unshow-desktop.lock"
exec 200>"$LOCK_FILE"
flock -w 1 200 || exit 1

STATE_FILE="/tmp/is-showing-desktop.state"

# CUR_ACTV_WIN_ID_HEX=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $NF}')
CUR_ACTV_WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
CUR_ACTV_WIN_ID_HEX=$(printf "0x%08llx" "$CUR_ACTV_WIN_ID_DEC" 2>/dev/null || printf "0x%08x" "$CUR_ACTV_WIN_ID_DEC" 2>/dev/null)

DESKTOP_MANAGER_FILE="$HOME/willyhorizont.github.io/.config/desktop-manager.sh"
DESKTOP_MANAGER=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$DESKTOP_MANAGER_FILE" 2>/dev/null)
[ -z "$DESKTOP_MANAGER" ] && DESKTOP_MANAGER=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$HOME/willyhorizont.github.io/linux-debian-lxde/desktop-manager.sh" 2>/dev/null)
case "$DESKTOP_MANAGER" in
    "nemo-desktop &")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "nemo-desktop.Nemo-desktop" && $9 == "Desktop" {print $1}')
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
    "spacefm --desktop &")
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "spacefm.Spacefm" && $9 == "spacefm" {print $1}')
        ;;
    *)
        DESKTOP_WID_HEX=$(wmctrl -l -x -G 2>/dev/null | awk '$7 == "nemo-desktop.Nemo-desktop" && $9 == "Desktop" {print $1}')
        ;;
esac

IS_DESKTOP_ACTIVE=false
if { [ -n "$DESKTOP_WID_HEX" ] && [ "$CUR_ACTV_WIN_ID_HEX" = "$DESKTOP_WID_HEX" ]; } || xprop -id "$CUR_ACTV_WIN_ID_HEX" _NET_WM_WINDOW_TYPE 2>/dev/null | grep -q "_NET_WM_WINDOW_TYPE_DESKTOP"; then
    IS_DESKTOP_ACTIVE=true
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
    [ -n "$CUR_ACTV_WIN_ID_HEX" ] && [ "$IS_DESKTOP_ACTIVE" = false ] && wmctrl -i -a "$CUR_ACTV_WIN_ID_HEX" >/dev/null 2>&1
}

if [ "$1" != "--on-active-window-change" ]; then
    if [ "$IS_DESKTOP_ACTIVE" = true ] || xprop -root _NET_SHOWING_DESKTOP 2>/dev/null | grep -q "= 1"; then
        rm -f "$STATE_FILE"
        xdotool key ctrl+super+d
    fi
else
    if [ "$IS_DESKTOP_ACTIVE" = true ] || xprop -root _NET_SHOWING_DESKTOP 2>/dev/null | grep -q "= 1"; then
        touch "$STATE_FILE"
    elif [ -f "$STATE_FILE" ] && [ -n "$CUR_ACTV_WIN_ID_HEX" ]; then
        rm -f "$STATE_FILE"
        restore_hidden_wins_in_cur_ws
    fi
fi
