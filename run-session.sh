#!/bin/bash

SCRIPT_NAME="run-session.sh"

for pid in $(pgrep -f ".*willyhorizont.*${SCRIPT_NAME}.*"); do
    if [ "$pid" != "$$" ]; then
        kill -9 "$pid" 2>/dev/null
    fi
done

case "$DESKTOP_SESSION" in
    LXDE|openbox)
        ;;
    i3)
        ;;
    *)
        notify-send "[$SCRIPT_NAME]" "Unsupported DESKTOP_SESSION: [$DESKTOP_SESSION]"
        exit 1
        ;;
esac

set_ws_nms_len() {
    local ws_nms_len_nu="$1"
    case "$DESKTOP_SESSION" in
        LXDE|openbox)
            xdotool set_num_desktops "$ws_nms_len_nu"
            ;;
    esac
}

mov_cur_win() {
    local wid="$1"
    local tgt_ws_nm="$2"
    case "$DESKTOP_SESSION" in
        LXDE|openbox)
            xdotool set_desktop_for_window "$wid" "$((tgt_ws_nm - 1))"
            ;;
        i3)
            i3-msg "[id=$wid] move container to workspace $tgt_ws_nm"
            ;;
    esac
}

goto_ws() {
    local tgt_ws_nm="$1"
    case "$DESKTOP_SESSION" in
        LXDE|openbox)
            xdotool set_desktop "$((tgt_ws_nm - 1))"
            ;;
        i3)
            i3-msg "workspace $tgt_ws_nm"
            ;;
    esac
}

CUR_ACTV_WIN_ID=$(xdotool getactivewindow 2>/dev/null)
set_ws_nms_len 6
mov_cur_win "$CUR_ACTV_WIN_ID" 3

goto_ws 6
wid_vsc_lxde=$(wmctrl -l -x -G | awk '$7 == "com.microsoft.vscode.com.microsoft.VSCode" && (index($0, "linux-debian-lxde") || index($0, "linux-debian-lxde | ~/Codes/linux-debian-lxde")) {print $1}' 2>/dev/null)
if [ -z "$wid_vsc_lxde" ]; then
    code "$HOME/Codes/linux-debian-lxde/" &
fi
while true; do
    wid_vsc_lxde=$(wmctrl -l -x -G | awk '$7 == "com.microsoft.vscode.com.microsoft.VSCode" && (index($0, "linux-debian-lxde") || index($0, "linux-debian-lxde | ~/Codes/linux-debian-lxde")) {print $1}' 2>/dev/null)
    if [ -n "$wid_vsc_lxde" ]; then
        break
    fi
    sleep 0.2
done
set_ws_nms_len 6

goto_ws 5
wid_vsc_lnx=$(wmctrl -l -x -G | awk -v wid_blckls="$wid_vsc_lxde" '$7 == "com.microsoft.vscode.com.microsoft.VSCode" && (index($0, "linux") || index($0, "linux | ~/Codes/linux")) && $1 != wid_blckls {print $1}' 2>/dev/null)
if [ -z "$wid_vsc_lnx" ]; then
    code "$HOME/Codes/linux/" &
fi
while true; do
    wid_vsc_lnx=$(wmctrl -l -x -G | awk -v wid_blckls="$wid_vsc_lxde" '$7 == "com.microsoft.vscode.com.microsoft.VSCode" && (index($0, "linux") || index($0, "linux | ~/Codes/linux")) && $1 != wid_blckls {print $1}' 2>/dev/null)
    if [ -n "$wid_vsc_lnx" ]; then
        break
    fi
    sleep 0.2
done
set_ws_nms_len 6

goto_ws 3
NEW_TABS=(
    "file://$HOME/Codes/linux-debian-lxde"
    "file://$HOME/Codes/linux"
    "file://$HOME/Pictures/Screenshots"
    "file://$HOME/.local/share/applications"
    "file:///usr/share/applications"
    "file://$HOME/.config/xfce4"
)
for wid in $(wmctrl -l -x -G | awk '$7 == "caja.Caja" {print $1}' 2>/dev/null); do
    xdotool windowclose "$wid" >/dev/null 2>&1
done
sleep 0.2
setsid -f caja --tabs "${NEW_TABS[@]}" >/dev/null 2>&1
while true; do
    wid_fm=$(wmctrl -l -x -G | awk '$7 == "caja.Caja" {print $1}' 2>/dev/null)
    if [ -n "$wid_fm" ]; then
        break
    fi
    sleep 0.2
done
set_ws_nms_len 6

# goto_ws 2
# wid_chrm=$(wmctrl -l -x -G | awk '$7 == "chromium.Chromium" {print $1}' 2>/dev/null)
# if [ -z "$wid_chrm" ]; then
#     chromium &
# fi
# while true; do
#     wid_chrm=$(wmctrl -l -x -G | awk '$7 == "chromium.Chromium" {print $1}' 2>/dev/null)
#     if [ -n "$wid_chrm" ]; then
#         break
#     fi
#     sleep 0.2
# done
# set_ws_nms_len 6

goto_ws 1
wid_brv=$(wmctrl -l -x -G | awk '$7 == "brave-browser.Brave-browser" {print $1}' 2>/dev/null)
if [ -z "$wid_brv" ]; then
    brave-browser &
fi
while true; do
    wid_brv=$(wmctrl -l -x -G | awk '$7 == "brave-browser.Brave-browser" {print $1}' 2>/dev/null)
    if [ -n "$wid_brv" ]; then
        break
    fi
    sleep 0.2
done
set_ws_nms_len 6
