#!/bin/bash

SCRIPT_NAME="start-desktop.sh"
KILL_ONLY=false

for arg in "$@"; do
    if [ "$arg" = "--kill" ]; then
        KILL_ONLY=true
        break
    fi
done

if [ "$KILL_ONLY" = false ]; then
    case "$DESKTOP_SESSION" in
        LXDE|openbox|i3)
            ;;
        *)
            notify-send "[$SCRIPT_NAME]" "Unsupported DESKTOP_SESSION: [$DESKTOP_SESSION]"
            exit 1
            ;;
    esac
fi

for pid in $(pgrep -f ".*start-desktop.*"); do
    if [ "$pid" != "$$" ]; then
        kill -9 "$pid" 2>/dev/null
    fi
done

get_genmon_ids() {
    XFCE4_PANEL_ITEMS_DIR="$HOME/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel"
    GENMON_IDS=$(ls "$XFCE4_PANEL_ITEMS_DIR"/genmon-*.rc 2>/dev/null | sed -E 's/.*genmon-([0-9]+)\.rc/\1/')
}

# close_unwanted_wins() {
#     [ -z "$OPEN_WINS_DATA" ] && return 0
#     local wids_xfce4_panel_error_dialog
#     wids_xfce4_panel_error_dialog=$(echo "$OPEN_WINS_DATA" | awk '$2 != "-1" && $7 == "xfce4-panel.Xfce4-panel" && $9 == "" {print $1}')
#     if [ -n "$wids_xfce4_panel_error_dialog" ]; then
#         while read -r wid; do
#             [ -n "$wid" ] && xdotool windowclose "$wid" 2>/dev/null
#         done <<< "$wids_xfce4_panel_error_dialog"
#     fi
#     local wids_xfce4_panel_plugin_restart_dialog
#     wids_xfce4_panel_plugin_restart_dialog=$(echo "$OPEN_WINS_DATA" | awk '$2 != "-1" && $7 == "xfce4-panel.Xfce4-panel" && $9 == "Plugin" && $10 == "Restart" {print $1}')
#     if [ -n "$wids_xfce4_panel_plugin_restart_dialog" ]; then
#         while read -r wid; do
#             [ -n "$wid" ] && xdotool windowclose "$wid" 2>/dev/null
#         done <<< "$wids_xfce4_panel_plugin_restart_dialog"
#     fi
# }

# "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*dmn-auto-tiling.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*xpenguins.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*dmn-screensavr.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*tux-indctr.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pidwait.*xpenguins.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*libwhiskermenu.*so 1 .*whiskermenu Whisker Menu.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*libdocklike.*so 2 .*docklike Docklike.*"
get_genmon_ids
for genmon_id in $GENMON_IDS; do
    "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*libgenmon.*so ${genmon_id} .*genmon Generic Monitor.*"
done
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*libsystray.*so 4 .*systray Status Tray Plugin.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*xfce4.*wrapper.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*dbus-monitor.*bluez.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*nmcli monitor.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*inotifywait.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*source.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*sink.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*udevadm monitor --udev --subsystem-match=power_supply --subsystem-match=backlight.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pidwait.*xpenguins.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*dbus-monitor.*bluez.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*nmcli monitor.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*inotifywait.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*source.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*sink.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*udevadm monitor --udev --subsystem-match=power_supply --subsystem-match=backlight.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*wrkspc-indctr.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*rofi-windows-taskbar-mac-dock.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*bt.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*net.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*cam.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*mic.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*vol.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*powr-indctr.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*SuckMyClock.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*SPRM.*"

pkill -9 -f "tint2.*tint2-top-bar" 2>/dev/null
while true; do
    OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
    # close_unwanted_wins
    if [ -z "$(echo "$OPEN_WINS_DATA" | awk '$2 == "-1" && $7 == "tint2.Tint2" && $9 == "tint2-top-bar" {print $0}' 2>/dev/null)" ]; then
        break
    fi
    sleep 0.2
done

pkill -9 -f "tint2.*tint2-bottom-panel" 2>/dev/null
while true; do
    OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
    # close_unwanted_wins
    if [ -z "$(echo "$OPEN_WINS_DATA" | awk '$2 == "-1" && $7 == "tint2.Tint2" && $9 == "tint2-bottom-panel" {print $0}' 2>/dev/null)" ]; then
        break
    fi
    sleep 0.2
done

# xfce4-panel --quit >/dev/null 2>&1 # already tried not working
pkill -9 -x "xfce4-panel" 2>/dev/null
while true; do
    OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
    # close_unwanted_wins
    if [ -z "$(echo "$OPEN_WINS_DATA" | awk '$2 == "-1" && $7 == "xfce4-panel.Xfce4-panel" && $9 == "xfce4-panel" {print $0}' 2>/dev/null)" ]; then
        break
    fi
    sleep 0.2
done
pkill -9 -x "xfce4-appfinder" 2>/dev/null
pkill -9 -x "kupfer" 2>/dev/null
pkill -9 -x "synapse" 2>/dev/null

pkill -9 -x "xfconfd" 2>/dev/null
pkill -9 -x "xss-lock" 2>/dev/null

case "$DESKTOP_SESSION" in
    i3)
        xfdesktop --quit >/dev/null 2>&1
        ;;
esac

[ "$KILL_ONLY" = true ] && exit 0

APP_LAUNCHER_FILE="$HOME/willyhorizont.github.io/.config/app-launcher.sh"
APP_LAUNCHER=$(awk '{sub(/#.*/, ""); gsub(/^[[:space:]]+|[[:space:]]+$/, ""); if ($0 != "") {print; exit}}' "$APP_LAUNCHER_FILE" 2>/dev/null)
[ -z "$APP_LAUNCHER" ] && APP_LAUNCHER="xfce4-popup-whiskermenu"
case "$APP_LAUNCHER" in
    xfce4-appfinder)
        xfconf-query -c xfce4-panel -p /plugins/plugin-1 -r -R
        xfconf-query -c xfce4-panel -p /plugins/plugin-30 -n -t string -s "launcher"
        xfconf-query -c xfce4-panel -p /plugins/plugin-30/items -n -a -t string -s "xfce4-appfinder.desktop"
        mapfile -t PLUGIN_IDS < <(xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids | awk '/^[0-9]+$/ {print ($1 == 1 ? 30 : $1)}')
        ARGS=()
        for id in "${PLUGIN_IDS[@]}"; do
            ARGS+=(-t int -s "$id")
        done
        xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -r -R
        xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -n -a "${ARGS[@]}"
        ;;
    *)
        xfconf-query -c xfce4-panel -p /plugins/plugin-30 -r -R
        xfconf-query -c xfce4-panel -p /plugins/plugin-1 -r -R
        xfconf-query -c xfce4-panel -p /plugins/plugin-1 -n -t string -s "whiskermenu"
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/menu-width -n -t int -s 470
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/menu-height -n -t int -s 370
        FAV_APPS_LIST_FILE_PATH="$HOME/willyhorizont.github.io/.config/fav-apps.txt"
        [ ! -f "$FAV_APPS_LIST_FILE_PATH" ] && FAV_APPS_LIST_FILE_PATH="$HOME/willyhorizont.github.io/linux-debian-lxde/fav-apps.txt"
        mapfile -t FAV_DESKTOPS < <(awk '!/^[[:space:]]*(#|$)/ && $2 != "" {print $2 ".desktop"}' "$FAV_APPS_LIST_FILE_PATH")
        FAV_APPS=()
        for fav in "${FAV_DESKTOPS[@]}"; do
            FAV_APPS+=(-t string -s "$fav")
        done
        if [ "${#FAV_APPS[@]}" -gt 0 ]; then
            xfconf-query -c xfce4-panel -p /plugins/plugin-1/favorites -r -R 2>/dev/null
            xfconf-query -c xfce4-panel -p /plugins/plugin-1/favorites -n -a "${FAV_APPS[@]}"
        fi
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/button-icon -n -t string -s "distributor-logo-debian"
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/button-title -n -t string -s "Windows Start Menu"
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/view-mode -n -t int -s 1
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/launcher-show-name -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/launcher-show-tooltip -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/launcher-show-description -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/launcher-icon-size -n -t int -s 1
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/position-categories-horizontal -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/position-categories-alternate -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/position-profile-alternate -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/position-search-alternate -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/position-commands-alternate -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/button-single-row -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/default-category -n -t int -s 0
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/hover-switch-category -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/stay-on-focus-out -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/sort-categories -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/recent-items-max -n -t int -s 0
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/favorites-in-recent -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/confirm-session-command -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-settings -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/command-lockscreen -n -t string -s "xtrlock"
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-switchuser -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-logoutuser -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/command-logoutuser -n -t string -s 'sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh --logout"'
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-restart -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/command-restart -n -t string -s 'sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh --reboot"'
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-shutdown -n -t bool -s true
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/command-shutdown -n -t string -s 'sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh"'
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-suspend -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/command-suspend -n -t string -s 'sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh --suspend"'
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-hibernate -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-menueditor -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-profile -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/show-command-logout -n -t bool -s false
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/command-logout -n -t string -s 'sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh"'
        xfconf-query -c xfce4-panel -p /plugins/plugin-1/search-actions -n -t int -s 0
        mapfile -t PLUGIN_IDS < <(xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids | awk '/^[0-9]+$/ {print ($1 == 30 ? 1 : $1)}')
        ARGS=()
        for id in "${PLUGIN_IDS[@]}"; do
            ARGS+=(-t int -s "$id")
        done
        xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -r -R
        xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -n -a "${ARGS[@]}"
        ;;
esac

openbox --reconfigure

xset -dpms >/dev/null 2>&1 &
xset s 240 240 >/dev/null 2>&1 &
xset s noblank >/dev/null 2>&1 &
xss-lock --transfer-sleep-lock -- xtrlock &

(until pactl info >/dev/null 2>&1; do true; done && pactl set-source-mute @DEFAULT_SOURCE@ 1) >/dev/null 2>&1 &

setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/blu-lght-fltr.sh" >/dev/null 2>&1

hsetroot -fill "$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg" &

setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-desktop.sh" >/dev/null 2>&1

BAR_PANEL_FILE="$HOME/willyhorizont.github.io/.config/bar-panel.sh"
BAR_PANEL=$(awk '{sub(/#.*/, ""); gsub(/^[[:space:]]+|[[:space:]]+$/, ""); if ($0 != "") {print; exit}}' "$BAR_PANEL_FILE" 2>/dev/null)
[ -z "$BAR_PANEL" ] && BAR_PANEL="xfce4-panel"
case "$BAR_PANEL" in
    tint2)
        tint2 -c "$HOME/willyhorizont.github.io/.config/tint2-bottom-panel" &
        while true; do
            OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
            if [ -n "$(echo "$OPEN_WINS_DATA" | awk '$2 == "-1" && $7 == "tint2.Tint2" && $9 == "tint2-bottom-panel" {print $0}' 2>/dev/null)" ]; then
                break
            fi
            # close_unwanted_wins
            sleep 0.2
        done
        tint2 -c "$HOME/willyhorizont.github.io/.config/tint2-top-bar" &
        while true; do
            OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
            if [ -n "$(echo "$OPEN_WINS_DATA" | awk '$2 == "-1" && $7 == "tint2.Tint2" && $9 == "tint2-top-bar" {print $0}' 2>/dev/null)" ]; then
                break
            fi
            # close_unwanted_wins
            sleep 0.2
        done
        ;;
    *)
        setsid -f xfce4-panel >/dev/null 2>&1
        declare -A GENMON_MAP=(
            [21]="Toggle Show Desktop"
            [22]="Toggle Notification History"
            [23]="powr-indctr.sh"
            [24]="vol.sh"
            [25]="mic.sh"
            [26]="cam.sh"
            [27]="net.sh"
            [28]="bt.sh"
            [29]="tux-indctr.sh"
            [41]="SPRM"
            [42]="uptime"
            [43]="SuckMyClock"
            [44]="WhoAmI"
            [45]="WhatIsThis"
            [46]="Available"
            [47]="Space"
        )
        get_genmon_ids
        is_all_genmons_ready() {
            for genmon_id in $GENMON_IDS; do
                local desc="${GENMON_MAP[$genmon_id]:-Unknown ($genmon_id)}"
                if pgrep -f ".*libgenmon.*so ${genmon_id} .*genmon Generic Monitor.*" >/dev/null; then
                    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[GENMON_READY_STATUS] [READY] $genmon_id - $desc"
                else
                    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[GENMON_READY_STATUS] [WAITING] $genmon_id - $desc"
                    return 1
                fi
            done
            return 0
        }
        MAX_WAIT=25 # 5 sec (25 x 0.2s)
        wc=0
        while [ "$wc" -lt "$MAX_WAIT" ]; do
            OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
            # close_unwanted_wins
            IS_PANEL_READY=$(echo "$OPEN_WINS_DATA" | awk '$2 == "-1" && $7 == "xfce4-panel.Xfce4-panel" && $9 == "xfce4-panel" {print $0}' 2>/dev/null)
            IS_START_MENU_READY=$(pgrep -f ".*libwhiskermenu.*so 1 .*whiskermenu Whisker Menu.*")
            IS_DOCKLIKE_READY=$(pgrep -f ".*libdocklike.*so 2 .*docklike Docklike.*")
            IS_SYSTRAY_READY=$(pgrep -f ".*libsystray.*so 4 .*systray Status Tray Plugin.*")
            "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[PANEL_READY_STATUS] ${IS_PANEL_READY:-WAITING}"
            "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[START_MENU_READY_STATUS] ${IS_START_MENU_READY:-WAITING}"
            "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[DOCKLIKE_READY_STATUS] ${IS_DOCKLIKE_READY:-WAITING}"
            "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[SYSTRAY_READY_STATUS] ${IS_SYSTRAY_READY:-WAITING}"
            if true &&
                [ -n "$IS_PANEL_READY" ] &&
                [ -n "$IS_START_MENU_READY" ] &&
                [ -n "$IS_DOCKLIKE_READY" ] &&
                is_all_genmons_ready &&
                [ -n "$IS_SYSTRAY_READY" ] &&
                true; then
                "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[PANEL_INIT] All panel items ready!"
                break
            fi
            wc=$((wc + 1))
            sleep 0.2
        done
        setsid -f xfce4-panel --restart >/dev/null 2>&1
        ;;
esac

case "$DESKTOP_SESSION" in
    LXDE|openbox)
        # setsid bash -c "$HOME/willyhorizont.github.io/linux-debian-lxde/dmn-auto-tiling.sh" >/dev/null 2>&1 &

        # setsid bash -c "$HOME/willyhorizont.github.io/linux-debian-lxde/dmn-screensavr.sh" >/dev/null 2>&1 &
        # setsid "$HOME/willyhorizont.github.io/linux-debian-lxde/dmn-screensavr.sh" >/dev/null 2>&1 &
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/dmn-screensavr.sh" >/dev/null 2>&1
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/wrkspc-indctr.sh" --mgr-mode --nmbrz-mode >/dev/null 2>&1
        ;;
    i3)
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/wrkspc-indctr.sh" --desktop-mode >/dev/null 2>&1
        ;;
    *)
        ;;
esac
