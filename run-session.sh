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
    local wid_dec="$1"
    local tgt_ws_nm="$2"
    case "$DESKTOP_SESSION" in
        LXDE|openbox)
            xdotool set_desktop_for_window "$wid_dec" "$((tgt_ws_nm - 1))"
            ;;
        i3)
            i3-msg "[id=$wid_dec] move container to workspace $tgt_ws_nm"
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

CUR_ACTV_WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
set_ws_nms_len 6
mov_cur_win "$CUR_ACTV_WIN_ID_DEC" 3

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

FILE_MAN="thunar"
goto_ws 3
NEW_TABS=(
    "file://$HOME/Codes/linux-debian-lxde"
    "file://$HOME/Codes/linux"
    "file://$HOME/Pictures/Screenshots"
    "file://$HOME/.local/share/applications"
    "file:///usr/share/applications"
)
if false; then
    true
elif [ "$FILE_MAN" = "thunar" ]; then
    thunar -q 2>/dev/null
    while pgrep -x "thunar" >/dev/null; do
        sleep 0.2
    done
    EXISTING_TABS=$(xfconf-query -c thunar -p /last-tabs-left 2>/dev/null | grep '^file://')
    ALL_TABS=$(printf "%s\n" "$EXISTING_TABS" "${NEW_TABS[@]}" | awk '!seen[$0]++ && NF')
    ARGS=()
    while IFS= read -r uri; do
        [ -n "$uri" ] && ARGS+=(-t string -s "$uri")
    done <<< "$ALL_TABS"
    xfconf-query -c thunar -p /last-restore-tabs -n -t bool -s true 2>/dev/null || \
    xfconf-query -c thunar -p /last-restore-tabs -s true
    xfconf-query -c thunar -p /last-tabs-left -r -R 2>/dev/null
    xfconf-query -c thunar -p /last-tabs-left -n "${ARGS[@]}" --force-array
    setsid -f thunar >/dev/null 2>&1
    awk_filter='$7 == "Thunar.Thunar" || $7 == "thunar.Thunar" {print $1}'
elif [ "$FILE_MAN" = "caja" ]; then
    setsid -f caja --tabs "${NEW_TABS[@]}" >/dev/null 2>&1
    awk_filter='$7 == "caja.Caja" {print $1}'
fi
while true; do
    wid_fm=$(wmctrl -l -x -G | awk "$awk_filter" 2>/dev/null)
    [ -n "$wid_fm" ] && break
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
