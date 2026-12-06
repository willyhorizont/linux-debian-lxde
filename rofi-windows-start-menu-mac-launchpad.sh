#!/bin/bash

export XDG_CURRENT_DESKTOP="$DESKTOP_SESSION"

SCRIPT_NAME="rofi-windows-start-menu-mac-launchpad.sh"
YOFFSET=32
WIDTH_IN_PX=370
INDICATOR_MODE=false
SPOTLIGHT_MODE=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --indicator)
            INDICATOR_MODE=true
            shift
        ;;
        --spotlight)
            SPOTLIGHT_MODE=true
            shift
        ;;
        --yoffset)
            YOFFSET="$2"
            shift 2
        ;;
        --width-in-px)
            WIDTH_IN_PX="$2"
            shift 2
        ;;
        *)
            shift
        ;;
    esac
done

MENU_FILE="$HOME/willyhorizont.github.io/.config/menu.sh"
MENU=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$MENU_FILE" 2>/dev/null)
[ -z "$MENU" ] && MENU=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$HOME/willyhorizont.github.io/linux-debian-lxde/menu.sh" 2>/dev/null)
if [ "$INDICATOR_MODE" = false ] && [ "$SPOTLIGHT_MODE" = false ]; then
    case "$MENU" in
        "xfce4-popup-whiskermenu &")
            ! command -v xfce4-popup-whiskermenu >/dev/null 2>&1 && exit 1
            xfce4-popup-whiskermenu >/dev/null 2>&1 && exit 0
            ;;
        "xfce4-appfinder &")
            ! command -v xfce4-appfinder >/dev/null 2>&1 && exit 1
            if pgrep -x "xfce4-appfinder" >/dev/null; then
                xfce4-appfinder --quit >/dev/null 2>&1
            else
                xfce4-appfinder >/dev/null 2>&1 &
            fi
            exit 0
            ;;
        *)
            ;;
    esac
fi

if [ "$SPOTLIGHT_MODE" = true ]; then
    rofi -modi "All Apps:$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-apps-provider.sh" -show "All Apps" -theme-str "promptbox { children: [ textbox-title ]; } textbox-title { background-color: transparent; text-color: #FF1493; str: \"$SCRIPT_NAME\"; padding: 0px; margin: 2px 8px 0px 8px; }"
    exit 0
fi

if [ "$INDICATOR_MODE" = true ]; then
    ICON_NAME="distributor-logo-debian"
    ICON_PATH=$(find /usr/share/icons/Papirus /usr/share/icons/Papirus-Light /usr/share/icons/Papirus-Dark /usr/share/icons /usr/share/pixmaps "$HOME/.local/share/icons" -name "${ICON_NAME}.png" -o -name "${ICON_NAME}.svg" 2>/dev/null | awk '
    {
        if ($0 ~ /scalable/) {
            size = 9999
        } else {
            match($0, /[0-9]+x[0-9]+/)
            if (RSTART > 0) {
                split(substr($0, RSTART, RLENGTH), parts, "x")
                size = parts[1]
            } else {
                size = 0
            }
        }
        if (tolower($0) ~ /papirus/) {
            priority = 100000 + size
        } else {
            priority = size
        }
        print priority, $0
    }' | sort -nr -k1 | awk '{print $2}' | head -n 1)
    set_fallback_icon_path() {
        local icon_path="$1"
        [ -z "$ICON_PATH" ] && [ -f "$icon_path" ] && ICON_PATH="$icon_path"
    }
    set_fallback_icon_path "/usr/share/icons/Papirus/32x32/mimetypes/unknown.svg"
    set_fallback_icon_path "/usr/share/icons/breeze/emblems/22/emblem-question.svg"
    set_fallback_icon_path "/usr/share/icons/Adwaita/scalable/status/image-missing.svg"
    set_fallback_icon_path "/usr/share/icons/Papirus/32x32/status/image-missing.svg"
    set_fallback_icon_path "/usr/share/icons/breeze/status/22/image-missing.svg"
    printf "%s\n\n" "$ICON_PATH"
    TOOLTIP_TXT=$(cat << EOF
$SCRIPT_NAME
EOF
    )
    printf "\e[2J%s\n" "$TOOLTIP_TXT" 1>&2
    exit 0
fi

rofi -modi "All Apps:$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-apps-provider.sh,Exit ⏻:$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-apps-provider.sh --exit-mode" -show "All Apps" -theme-str "configuration { location: 7; anchor: 7; yoffset: -${YOFFSET}; xoffset: 0; } window { width: ${WIDTH_IN_PX}px; } promptbox { children: [ textbox-title ]; } textbox-title { background-color: transparent; text-color: #FF1493; str: \"$SCRIPT_NAME\"; padding: 0px; margin: 2px 8px 0px 8px; } mainbox { children: [ inputbar, listview, mode-switcher ]; }"
