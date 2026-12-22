#!/bin/bash

SCRIPT_NAME="run-session.sh"

for pid in $(pgrep -f ".*willyhorizont.*${SCRIPT_NAME}.*"); do
    if [ "$pid" != "$$" ]; then
        kill -9 "$pid" 2>/dev/null
    fi
done

set_ws_nms_len() {
    local ws_nms_len_nu="$1"
    case "$DESKTOP_SESSION" in
        i3)
            ;;
        awesome)
            awesome-client "_G.tgt_ws_nm = '$ws_nms_len_nu'; dofile('$HOME/willyhorizont.github.io/linux-debian-lxde/awesome/set-num-ws.lua')"
            ;;
        *)
            # LXDE|openbox or any EWMH compliant WM [_NET_NUMBER_OF_DESKTOPS]
            xdotool set_num_desktops "$ws_nms_len_nu"
            # wmctrl -n "$ws_nms_len_nu"
            ;;
    esac
}

mov_cur_win() {
    local wid_dec="$1"
    local tgt_ws_nm="$2"
    case "$DESKTOP_SESSION" in
        i3)
            i3-msg "[id=$wid_dec] move container to workspace $tgt_ws_nm"
            ;;
        *)
            # LXDE|openbox or any EWMH compliant WM
            xdotool set_desktop_for_window "$wid_dec" "$((tgt_ws_nm - 1))"
            ;;
    esac
}

goto_ws() {
    local tgt_ws_nm="$1"
    case "$DESKTOP_SESSION" in
        i3)
            i3-msg "workspace $tgt_ws_nm"
            ;;
        *)
            # LXDE|openbox or any EWMH compliant WM
            xdotool set_desktop "$((tgt_ws_nm - 1))"
            ;;
    esac
}

CUR_ACTV_WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
set_ws_nms_len 6
mov_cur_win "$CUR_ACTV_WIN_ID_DEC" 4

goto_ws 6
wid_vsc_lxde=$(wmctrl -l -x -G | awk '$7 == "com.microsoft.vscode.com.microsoft.VSCode" && (index($0, "linux-debian-lxde") || index($0, "linux-debian-lxde | ~/Codes/linux-debian-lxde")) {print $1}' 2>/dev/null)
if [ -z "$wid_vsc_lxde" ]; then
    code "$HOME/Codes/linux-debian-lxde/" &
fi
while true; do
    wid_vsc_lxde=$(wmctrl -l -x -G | awk '$7 == "com.microsoft.vscode.com.microsoft.VSCode" && (index($0, "linux-debian-lxde") || index($0, "linux-debian-lxde | ~/Codes/linux-debian-lxde")) {print $1}' 2>/dev/null)
    [ -n "$wid_vsc_lxde" ] && break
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
    [ -n "$wid_vsc_lnx" ] && break
    sleep 0.2
done
set_ws_nms_len 6

goto_ws 3
NEW_TABS=(
    "$HOME/Codes/linux-debian-lxde"
    "$HOME/Codes/linux"
    "$HOME/Pictures/Screenshots"
    "$HOME/.local/share/applications"
    "/usr/share/applications"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/open-dir.sh" thunar "${NEW_TABS[@]}"
set_ws_nms_len 6

# goto_ws 2
# wid_chrm=$(wmctrl -l -x -G | awk '$7 == "chromium.Chromium" {print $1}' 2>/dev/null)
# if [ -z "$wid_chrm" ]; then
#     chromium &
# fi
# while true; do
#     wid_chrm=$(wmctrl -l -x -G | awk '$7 == "chromium.Chromium" {print $1}' 2>/dev/null)
#     [ -n "$wid_chrm" ] && break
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
    [ -n "$wid_brv" ] && break
    sleep 0.2
done
set_ws_nms_len 6
