#!/bin/bash

SCRIPT_NAME="toggle-show-desktop.sh"

if ! command -v jq >/dev/null 2>&1; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Error: missing dependencies [jq]"
    exit 1
fi

LOCK_FILE="/tmp/i3-toggle-show-desktop.lock"
exec 200>"$LOCK_FILE"
flock -n 200 || exit 1

STAT_FILE="/tmp/i3-lst-actv-ws-b4-togl-shw-dsktp.state"

CUR_WS_I=$(xdotool get_desktop 2>/dev/null)

DESKTOP_MANAGER_FILE="$HOME/willyhorizont.github.io/.config/desktop-manager.sh"
DESKTOP_MANAGER=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$DESKTOP_MANAGER_FILE" 2>/dev/null)
[ -z "$DESKTOP_MANAGER" ] && DESKTOP_MANAGER=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$HOME/willyhorizont.github.io/linux-debian-lxde/desktop-manager.sh" 2>/dev/null)
case "$DESKTOP_MANAGER" in
    "nemo-desktop &")
        CUR_WS_WIDS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" | awk -v ws="$CUR_WS_I" '$2 == ws && ! ($7 == "nemo-desktop.Nemo-desktop" && $9 == "Desktop") {print $1}')
        ;;
    "spacefm --desktop &")
        CUR_WS_WIDS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" | awk -v ws="$CUR_WS_I" '$2 == ws && ! ($7 == "spacefm.Spacefm" && $9 == "spacefm") {print $1}')
        ;;
    "pcmanfm --desktop &")
        CUR_WS_WIDS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" | awk -v ws="$CUR_WS_I" '$2 == ws && ! ($7 == "pcmanfm.Pcmanfm" && $9 == "pcmanfm") {print $1}')
        ;;
    "xfdesktop &")
        CUR_WS_WIDS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" | awk -v ws="$CUR_WS_I" '$2 == ws && ! ($7 == "xfdesktop.Xfdesktop" && $9 == "Desktop") {print $1}')
        ;;
    "caja --force-desktop --no-default-window &")
        CUR_WS_WIDS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" | awk -v ws="$CUR_WS_I" '$2 == ws && ! ($7 == "desktop_window.Caja" && $9 == "Desktop") {print $1}')
        ;;
    *)
        CUR_WS_WIDS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" | awk -v ws="$CUR_WS_I" '$2 == ws && ! ($7 == "nemo-desktop.Nemo-desktop" && $9 == "Desktop") {print $1}')
        ;;
esac

if [ -z "$CUR_WS_WIDS" ]; then
    LST_WS=$(cat "$STAT_FILE" 2>/dev/null)
    rm -f "$STAT_FILE"
    if [ -n "$LST_WS" ] && i3-msg -t get_workspaces | jq -e --arg ws "$LST_WS" 'any(.[]; .name == $ws)' >/dev/null 2>&1; then
        i3-msg workspace "$LST_WS"
    else
        "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh" --prev --i3-mode
    fi
else
    CUR_WS_NM=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused==true).name')
    echo "$CUR_WS_NM" > "$STAT_FILE"
    WS_NM_NU=$(i3-msg -t get_workspaces | jq '[.[].num] | max + 1')
    i3-msg workspace "$WS_NM_NU"
fi
