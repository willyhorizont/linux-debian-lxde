#!/bin/bash

SCRIPT_NAME="start-desktop.sh"

KILL_ONLY=false

for arg in "$@"; do
    if [ "$arg" = "--kill" ]; then
        KILL_ONLY=true
        break
    fi
done

for pid in $(pgrep -f ".*willyhorizont.*start-desktop.*"); do
    if [ "$pid" != "$$" ]; then
        kill -9 "$pid" 2>/dev/null
    fi
done

get_genmon_ids() {
    XFCE4_PANEL_ITEMS_DIR="$HOME/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel"
    GENMON_IDS=$(ls "$XFCE4_PANEL_ITEMS_DIR"/genmon-*.rc 2>/dev/null | sed -E 's/.*genmon-([0-9]+)\.rc/\1/')
}

# xfce4-panel --quit >/dev/null 2>&1 # already tried not working
pkill -9 -x "xfce4-panel" 2>/dev/null
while true; do
    OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
    if [ -z "$(echo "$OPEN_WINS_DATA" | awk '$2 == "-1" && $7 == "xfce4-panel.Xfce4-panel" && $9 == "xfce4-panel" {print $0}' 2>/dev/null)" ]; then
        break
    fi
    sleep 0.2
done

# "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*dmn-auto-tiling.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*layout-win\.sh.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*idle\.sh.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*ws\.sh.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*toggle-float-tile\.sh.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*xpenguins.*"
pkill -9 -f "xterm.*-name welcome-window" 2>/dev/null
pkill -9 -f "xterm.*-name idle-window" 2>/dev/null

"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*rofi-windows-taskbar-mac-dock\.sh.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*decor-win\.sh.*"

"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*libwhiskermenu.*so 1 .*whiskermenu Whisker Menu.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*libdocklike.*so 2 .*docklike Docklike.*"
"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*libsystray.*so 4 .*systray Status Tray Plugin.*"

get_genmon_ids
for genmon_id in $GENMON_IDS; do
    "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*libgenmon.*so ${genmon_id} .*genmon Generic Monitor.*"
done

"$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*xfce4.*wrapper.*"

case "$DESKTOP_SESSION" in
    awesome)
        ;;
    *)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*inotifywait.*win-layout\.state.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pidwait.*xpenguins.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*xprop -root -spy _NET_ACTIVE_WINDOW _NET_CURRENT_DESKTOP _NET_NUMBER_OF_DESKTOPS.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*i3-msg -t subscribe -m.*workspace.*window.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*dbus-monitor.*bluez.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*nmcli monitor.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*inotifywait.*video0.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*source.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*sink.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*udevadm monitor --udev --subsystem-match=power_supply --subsystem-match=backlight.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*"

        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*inotifywait.*win-layout\.state.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pidwait.*xpenguins.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*xprop -root -spy _NET_ACTIVE_WINDOW _NET_CURRENT_DESKTOP _NET_NUMBER_OF_DESKTOPS.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*i3-msg -t subscribe -m.*workspace.*window.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*dbus-monitor.*bluez.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*nmcli monitor.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*inotifywait.*video0.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*source.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*pactl subscribe.*sink.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*udevadm monitor --udev --subsystem-match=power_supply --subsystem-match=backlight.*"
        
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*win-layout\.sh.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*idle-indctr\.sh.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*bt\.sh.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*net\.sh.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*cam\.sh.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*mic\.sh.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*vol\.sh.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*powr-indctr\.sh.*"

        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*uptime.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*SuckMyClock.*"
        "$HOME/willyhorizont.github.io/linux-debian-lxde/kill-until-die.sh" ".*willyhorizont.*SPRM.*"
        ;;
esac

pkill -9 -x "xfce4-appfinder" 2>/dev/null
pkill -9 -x "kupfer" 2>/dev/null
pkill -9 -x "synapse" 2>/dev/null

pkill -9 -x "tumblerd" 2>/dev/null
pkill -9 -x "xfconfd" 2>/dev/null
pkill -9 -x "xss-lock" 2>/dev/null

OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh")

# kill desktop manager start here

gsettings set org.nemo.desktop show-desktop-icons false
nemo-desktop --quit >/dev/null 2>&1

pcmanfm --desktop-off >/dev/null 2>&1

xfdesktop --quit >/dev/null 2>&1

# pkill -9 -f "spacefm --desktop" 2>/dev/null
gsettings set org.mate.background show-desktop-icons false
# pkill -9 -f "caja --force-desktop --no-default-window" 2>/dev/null
DESKTOP_MGR_WIDS=$(echo "$OPEN_WINS_DATA" | awk '(\
($7 == "nemo-desktop.Nemo-desktop"     && $9 == "Desktop") || \
($7 == "spacefm.Spacefm"               && $9 == "spacefm") || \
($7 == "pcmanfm.Pcmanfm"               && $9 == "pcmanfm") || \
($7 == "xfdesktop.Xfdesktop"           && $9 == "Desktop") || \
($7 == "desktop_window.Caja"           && $9 == "Desktop") || \
false) {print $1}')
for DESKTOP_MGR_WID_HEX in $DESKTOP_MGR_WIDS; do
    [ -n "$DESKTOP_MGR_WID_HEX" ] && xdotool windowclose "$DESKTOP_MGR_WID_HEX" >/dev/null 2>&1
done

# kill desktop manager end here

[ "$KILL_ONLY" = true ] && exit 0

case "$DESKTOP_SESSION" in
    i3|awesome|qtile|notion)
        python3 "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-gtk-css.py"
        ;;
    *)
        mkdir -p ~/.config/gtk-3.0/
        "$HOME/willyhorizont.github.io/linux-debian-lxde/cp-and-replace-user-home.sh" ~/willyhorizont.github.io/linux-debian-lxde/.config/gtk-3.0/gtk.css ~/.config/gtk-3.0/gtk.css
        mkdir -p ~/.config/gtk-4.0/
        "$HOME/willyhorizont.github.io/linux-debian-lxde/cp-and-replace-user-home.sh" ~/willyhorizont.github.io/linux-debian-lxde/.config/gtk-4.0/gtk.css ~/.config/gtk-4.0/gtk.css
        ;;
esac

mkdir -p ~/.config/xfce4/panel/launcher-32
case "$DESKTOP_SESSION" in
    awesome)
        WM_ICON="$HOME/willyhorizont.github.io/linux-debian-lxde/icons/awesome-logo.png"
        WM_BG_COLOR="#FF1493"
        WM_FG_COLOR="#FFFFFF"
        ;;
    i3)
        WM_ICON="$HOME/willyhorizont.github.io/linux-debian-lxde/icons/i3-logo.png"
        WM_BG_COLOR="#FF1493"
        WM_FG_COLOR="#FFFFFF"
        ;;
    LXDE)
        WM_ICON="$HOME/willyhorizont.github.io/linux-debian-lxde/icons/lxde-logo.png"
        WM_BG_COLOR="#000000"
        WM_FG_COLOR="#FFFFFF"
        ;;
    openbox)
        WM_ICON="$HOME/willyhorizont.github.io/linux-debian-lxde/icons/openbox-logo.png"
        WM_BG_COLOR="#FF1493"
        WM_FG_COLOR="#FFFFFF"
        ;;
    qtile)
        WM_ICON="$HOME/willyhorizont.github.io/linux-debian-lxde/icons/qtile-logo.png"
        WM_BG_COLOR="#FF1493"
        WM_FG_COLOR="#FFFFFF"
        ;;
    *)
        WM_ICON="search"
        WM_BG_COLOR="#FF1493"
        WM_FG_COLOR="#FFFFFF"
        ;;
esac

if [ -f "$HOME/.config/gtk-3.0/gtk.css" ]; then
    sed -i "s|^#launcher-32 button.*|#launcher-32 button { background-image: none; padding: 0px; min-width: 24px; min-height: 24px; border: 4px solid #FFFFFF; background-color: ${WM_BG_COLOR}; color: ${WM_FG_COLOR}; }|" "$HOME/.config/gtk-3.0/gtk.css"
    sed -i "s|^tooltip image.*|tooltip image { background-image: none; padding: 0px; min-width: 24px; min-height: 24px; border: 4px solid #FFFFFF; background-color: ${WM_BG_COLOR}; color: ${WM_FG_COLOR}; }|" "$HOME/.config/gtk-3.0/gtk.css"
fi

case "$DESKTOP_SESSION" in
    awesome)
        ;;
    *)
        cat << EOF > ~/.config/xfce4/panel/launcher-32/run-launcher.desktop
        [Desktop Entry]
        Type=Application
        Name=Run Launcher
        Comment=rofi
        Exec=sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --spotlight"
        Icon=$WM_ICON
        Terminal=false
EOF
        FAV_APPS_LIST_FILE_PATH="$HOME/willyhorizont.github.io/.config/fav-apps.txt"
        [ ! -f "$FAV_APPS_LIST_FILE_PATH" ] && FAV_APPS_LIST_FILE_PATH="$HOME/willyhorizont.github.io/linux-debian-lxde/fav-apps.txt"
        FAV_APPS=()
        [ -f "$FAV_APPS_LIST_FILE_PATH" ] && mapfile -t FAV_APPS < <(awk '!/^[[:space:]]*(#|$)/ && $2 != "" {sub(/\.desktop$/, "", $2); print $2}' "$FAV_APPS_LIST_FILE_PATH")
        MENU_FILE="$HOME/willyhorizont.github.io/.config/menu.sh"
        MENU=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$MENU_FILE" 2>/dev/null)
        MENU_GENMON_ID=61
        [ -z "$MENU" ] && MENU=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$HOME/willyhorizont.github.io/linux-debian-lxde/menu.sh" 2>/dev/null)
        case "$MENU" in
            "xfce4-appfinder &")
                xfconf-query -c xfce4-panel -p /plugins/plugin-1 -r -R 2>/dev/null
                xfconf-query -c xfce4-panel -p /plugins/plugin-$MENU_GENMON_ID -r -R 2>/dev/null
                xfconf-query -c xfce4-panel -p /plugins/plugin-$MENU_GENMON_ID -n -t string -s "launcher"
                xfconf-query -c xfce4-panel -p /plugins/plugin-$MENU_GENMON_ID/items -n -a -t string -s "xfce4-appfinder.desktop"
                mapfile -t PLUGIN_IDS < <(xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids | awk -v menu_genmon_id="$MENU_GENMON_ID" '/^[0-9]+$/ {print ($1 == 1 ? menu_genmon_id : $1)}')
                ARGS=()
                for id in "${PLUGIN_IDS[@]}"; do
                    ARGS+=(-t int -s "$id")
                done
                xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -r -R
                xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -n -a "${ARGS[@]}"
                ;;
            *)
                xfconf-query -c xfce4-panel -p /plugins/plugin-$MENU_GENMON_ID -r -R 2>/dev/null
                xfconf-query -c xfce4-panel -p /plugins/plugin-1 -r -R 2>/dev/null
                xfconf-query -c xfce4-panel -p /plugins/plugin-1 -n -t string -s "whiskermenu"
                xfconf-query -c xfce4-panel -p /plugins/plugin-1/menu-width -n -t int -s 470
                xfconf-query -c xfce4-panel -p /plugins/plugin-1/menu-height -n -t int -s 370
                if [ "${#FAV_APPS[@]}" -gt 0 ]; then
                    WHISKER_ARGS=()
                    for app_name in "${FAV_APPS[@]}"; do
                        WHISKER_ARGS+=(-t string -s "$app_name.desktop")
                    done
                    xfconf-query -c xfce4-panel -p /plugins/plugin-1/favorites -r -R 2>/dev/null
                    xfconf-query -c xfce4-panel -p /plugins/plugin-1/favorites -n -a "${WHISKER_ARGS[@]}"
                fi
                xfconf-query -c xfce4-panel -p /plugins/plugin-1/button-icon -n -t string -s "distributor-logo-debian"
                xfconf-query -c xfce4-panel -p /plugins/plugin-1/button-title -n -t string -s "Menu"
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
                mapfile -t PLUGIN_IDS < <(xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids | awk -v menu_genmon_id="$MENU_GENMON_ID" '/^[0-9]+$/ {print ($1 == menu_genmon_id ? 1 : $1)}')
                ARGS=()
                for id in "${PLUGIN_IDS[@]}"; do
                    ARGS+=(-t int -s "$id")
                done
                xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -r -R
                xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -n -a "${ARGS[@]}"
                ;;
        esac
        DOCKLIKE_FILE="$HOME/.config/xfce4/panel/docklike-2.rc"
        if [ -f "$DOCKLIKE_FILE" ] && [ "${#FAV_APPS[@]}" -gt 0 ]; then
            PINNED_APPS=$(printf "%s;" "${FAV_APPS[@]}")
            if grep -q "^pinned=" "$DOCKLIKE_FILE"; then
                sed -i "s|^pinned=.*|pinned=$PINNED_APPS|" "$DOCKLIKE_FILE"
            else
                echo "pinned=$PINNED_APPS" >> "$DOCKLIKE_FILE"
            fi
        fi
        ;;
esac

case "$DESKTOP_SESSION" in
    LXDE|openbox)
        openbox --reconfigure
        ;;
    *)
        ;;
esac

pgrep -x "picom" >/dev/null 2>&1 || setsid -f picom --backend=xrender --no-fading-openclose --no-fading-destroyed-argb --shadow-opacity=0 --blur-method=none --active-opacity=1.0 --inactive-opacity=1.0 --inactive-dim=0 --corner-radius=0 >/dev/null 2>&1
pgrep -x "dunst" >/dev/null 2>&1 || setsid -f dunst >/dev/null 2>&1
dunstctl reload 2>/dev/null || true
xset -dpms >/dev/null 2>&1 &
xset s 240 240 >/dev/null 2>&1 &
xset s noblank >/dev/null 2>&1 &
pgrep -x "xss-lock" >/dev/null 2>&1 || setsid -f xss-lock --transfer-sleep-lock -- xtrlock >/dev/null 2>&1

setsid -f bash -c 'until pactl info >/dev/null 2>&1; do sleep 0.5; done && pactl set-source-mute @DEFAULT_SOURCE@ 1' </dev/null >/dev/null 2>&1

setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/blu-lght-fltr.sh" >/dev/null 2>&1

hsetroot -fill "$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg" &

setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-desktop-manager.sh" >/dev/null 2>&1

case "$DESKTOP_SESSION" in
    awesome)
        ;;
    *)
        BAR_FILE="$HOME/willyhorizont.github.io/.config/bar.sh"
        BAR=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$BAR_FILE" 2>/dev/null)
        [ -z "$BAR" ] && BAR=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$HOME/willyhorizont.github.io/linux-debian-lxde/bar.sh" 2>/dev/null)
        case "$BAR" in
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
                    [29]="idle-indctr.sh"
                    [30]="ws"
                    [34]="ws btn prev"
                    [35]="ws btn next"
                    [36]="ws btn goto"
                    [37]="ws btn plus"
                    [38]="win-layout.sh"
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
        ;;
esac

case "$DESKTOP_SESSION" in
    LXDE|openbox)
        # setsid bash -c "$HOME/willyhorizont.github.io/linux-debian-lxde/dmn-auto-tiling.sh" >/dev/null 2>&1 &

        # setsid bash -c "$HOME/willyhorizont.github.io/linux-debian-lxde/idle.sh" >/dev/null 2>&1 &
        # setsid "$HOME/willyhorizont.github.io/linux-debian-lxde/idle.sh" >/dev/null 2>&1 &
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/layout-win.sh" </dev/null >/dev/null 2>&1
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/idle.sh" </dev/null >/dev/null 2>&1
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/ws.sh" --untrail-mode --numerize-mode </dev/null >/dev/null 2>&1
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/ws.sh" --empty-ws-mode </dev/null >/dev/null 2>&1
        ;;
    i3)
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/idle.sh" </dev/null >/dev/null 2>&1
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/ws.sh" --empty-ws-mode </dev/null >/dev/null 2>&1
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/i3/toggle-float-tile.sh" --daemon </dev/null >/dev/null 2>&1
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/i3/layout-win.sh" </dev/null >/dev/null 2>&1
        # setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/i3/decor-win.sh" >/dev/null 2>&1
        ;;
    awesome)
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/idle.sh" </dev/null >/dev/null 2>&1
        setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/ws.sh" --empty-ws-mode </dev/null >/dev/null 2>&1
        ;;
    qtile)
        ;;
    notion)
        ;;
    *)
        ;;
esac
