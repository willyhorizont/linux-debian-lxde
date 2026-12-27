#!/bin/bash

SCRIPT_NAME="rofi-windows-taskbar-mac-dock.sh"

if ! command -v wmctrl >/dev/null 2>&1 || ! command -v xprop >/dev/null 2>&1 || ! command -v xdotool >/dev/null 2>&1; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Error: missing dependencies [wmctrl x11-utils xdotool]"
    exit 1
fi

FAV_APPS_LIST_FILE_PATH="$HOME/willyhorizont.github.io/.config/fav-apps.txt"
[ ! -f "$FAV_APPS_LIST_FILE_PATH" ] && FAV_APPS_LIST_FILE_PATH="$HOME/willyhorizont.github.io/linux-debian-lxde/fav-apps.txt"
YOFFSET=32
XOFFSET=$((YOFFSET + 1))

declare -A ROFI_WINDOWS_TASK_VIEW_MAC_MISSION_CONTROL_ICON
ROFI_WINDOWS_TASK_VIEW_MAC_MISSION_CONTROL_ICON["workspace-switcher"]="workspace-switcher"
ROFI_WINDOWS_TASK_VIEW_MAC_MISSION_CONTROL_ICON["preferences-system-windows"]="preferences-system-windows"
ROFI_WINDOWS_TASK_VIEW_MAC_MISSION_CONTROL_ICON["view-pages-overview"]="view-pages-overview"
ROFI_WINDOWS_TASK_VIEW_MAC_MISSION_CONTROL_ICON["virtual-desktops"]="virtual-desktops"
ROFI_WINDOWS_TASK_VIEW_MAC_MISSION_CONTROL_ICON["window-duplicate"]="window-duplicate"

INVERT_MODE=false
INDICATOR_MODE=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --invert)
            INVERT_MODE=true
            shift
        ;;
        --indicator)
            INDICATOR_MODE=true
            shift
        ;;
        --index)
            APP_INDEX="$2"
            shift 2
        ;;
        --yoffset)
            YOFFSET="$2"
            shift 2
        ;;
        --xoffset)
            XOFFSET="$2"
            shift 2
        ;;
        *)  shift ;;
    esac
done

if [ "$INVERT_MODE" = true ]; then
    FILE_NAME="rofi-windows-task-view-mac-mission-control.sh"
    WM_CLASS="rofi-windows-task-view-mac-mission-control.sh"
    ICON_NAME="${ROFI_WINDOWS_TASK_VIEW_MAC_MISSION_CONTROL_ICON["workspace-switcher"]}"
    DISP_NM="rofi Windows Task View / Mac Mission Control"
else
    if [ -z "$APP_INDEX" ]; then
        notify-send "[$SCRIPT_NAME]" "Usage: $SCRIPT_NAME [--index fav-app-index] [--invert] [--indicator]"
        exit 1
    fi
    APP_DATA_LN=$(awk -v idx="$APP_INDEX" '!/^[[:space:]]*(#|$)/ && $1 == idx {print; exit}' "$FAV_APPS_LIST_FILE_PATH")
    if [ -z "$APP_DATA_LN" ]; then
        notify-send "[$SCRIPT_NAME]" "Error: Index [$APP_INDEX] not found in [$FAV_APPS_LIST_FILE_PATH]"
        exit 1
    fi
    FILE_NAME=$(echo "$APP_DATA_LN" | awk '{print $2}')
    WM_CLASS=$(echo "$APP_DATA_LN" | awk '{print $3}')
    ICON_NAME=$(echo "$APP_DATA_LN" | awk '{print $4}')
    DISP_NM=$(echo "$APP_DATA_LN" | awk '{$1=$2=$3=$4=""; sub(/^[ \t]+/, ""); print}')
fi

GET_OPEN_WINS_SCRIPT="$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh"

get_wids() {
    if [ "$INVERT_MODE" = true ]; then
        "$GET_OPEN_WINS_SCRIPT" | awk 'NR == FNR && !/^[[:space:]]*(#|$)/ && $3 != "" {fav[$3]=1; next} NR!=FNR && !($7 in fav) {print $1}' "$FAV_APPS_LIST_FILE_PATH" -
    else
        "$GET_OPEN_WINS_SCRIPT" | awk -v wm_class="$WM_CLASS" '$7 == wm_class {print $1}'
    fi
}

if [ "$INDICATOR_MODE" = false ]; then
    if [ "$INVERT_MODE" = true ]; then
        exit 0
    fi
    WIDS=$(get_wids)
    WID_COUNT=$(echo "$WIDS" | grep -c .)
    if [ "$WID_COUNT" -eq 0 ]; then
        coproc (gtk-launch "$FILE_NAME" > /dev/null 2>&1 || "$FILE_NAME" > /dev/null 2>&1)
        exit 0
    fi
    if [ "$WID_COUNT" -eq 1 ]; then
        xdotool windowactivate "$(echo "$WIDS" | tr -d '\n')" 2>/dev/null
        exit 0
    fi
    WS_NMS=$(xprop -root _NET_DESKTOP_NAMES 2>/dev/null | awk -F'"' '{for(i=2; i<=NF; i+=2) {gsub(/[^0-9]/, "", $i); print ($i != "" ? $i : "404")}}')
    ROFI_LIST=$("$GET_OPEN_WINS_SCRIPT" | awk -v ws_nms="$WS_NMS" -v wm_class="$WM_CLASS" '
        BEGIN {
            split(ws_nms, ws_nms_arr, "\n");
        }
        {
            if (NF == 0 || $2 == -1) next;
            if ($7 != wm_class) next;
            ws_nm = ws_nms_arr[$2 + 1];
            if (ws_nm == "") ws_nm = $2;
            gsub(/[^0-9]/, "", ws_nm);
            window_title = "";
            for(i=9; i<=NF; i++) {
                window_title = (window_title == "" ? $i : window_title " " $i);
            }
            lns[NR] = $1 " " ws_nm " " window_title
            wm_classes[NR] = $7
            if (length($7) > max_7) {
                max_7 = length($7)
            }
        }
        END {
            for (j = 1; j <= NR; j++) {
                if (!lns[j]) continue;
                split(lns[j], parts, " ");
                win_id = parts[1];
                ws = parts[2];
                match(lns[j], /([^ \t]+[ \t]+){2}/)
                title = substr(lns[j], RSTART + RLENGTH)
                fmt = sprintf("%%s    %%s    %%-%ds    %%s\n", max_7)
                printf fmt, win_id, ws, wm_classes[j], title
            }
        }
    ' | sort -V -k2)
    [ -z "$ROFI_LIST" ] && exit 0
    ROFI_THEME="configuration { location: 7; anchor: 7; yoffset: -${YOFFSET}; xoffset: ${XOFFSET}; } window { width: 90%; }"
    ROFI_INPUT=$(echo -e "$ROFI_LIST" | rofi -dmenu -i -p "[$SCRIPT_NAME] Switch between [$FILE_NAME] windows" -theme-str "$ROFI_THEME")
    [ -z "$ROFI_INPUT" ] && exit 0
    TRGT_WIN_ID=$(echo "$ROFI_INPUT" | awk '{print $1}')
    [ -n "$TRGT_WIN_ID" ] && xdotool windowactivate "$TRGT_WIN_ID" 2>/dev/null
    exit 0
fi

ICON_PATH=$(find /usr/share/icons /usr/share/pixmaps "$HOME/.local/share/icons" \( -name "${ICON_NAME}.png" -o -name "${ICON_NAME}.svg" \) 2>/dev/null | awk '
BEGIN { best_prio = -1; best_path = "" }
{
    if ($0 ~ /scalable/) {
        size = 9999
    } else if (match($0, /[0-9]+x[0-9]+/)) {
        split(substr($0, RSTART, RLENGTH), parts, "x")
        size = parts[1] + 0
    } else {
        size = 0
    }
    priority = (tolower($0) ~ /papirus/) ? (100000 + size) : size
    if (priority > best_prio) {
        best_prio = priority
        best_path = $0
    }
}
END { if (best_path != "") print best_path }')
set_fallback_icon_path() {
    local icon_path="$1"
    [ -z "$ICON_PATH" ] && [ -f "$icon_path" ] && ICON_PATH="$icon_path"
}
set_fallback_icon_path "/usr/share/icons/Papirus/32x32/mimetypes/unknown.svg"
set_fallback_icon_path "/usr/share/icons/breeze/emblems/22/emblem-question.svg"
set_fallback_icon_path "/usr/share/icons/Adwaita/scalable/status/image-missing.svg"
set_fallback_icon_path "/usr/share/icons/Papirus/32x32/status/image-missing.svg"
set_fallback_icon_path "/usr/share/icons/breeze/status/22/image-missing.svg"

print_indicator_and_tooltip() {
    local wid_count="$1"
    local indicator
    local tooltip_txt
    if [ "$wid_count" -gt 0 ]; then
        indicator="<span background='#FFFFFF' foreground='#FF1493'>+</span>]"
    else
        indicator="<span background='#FFFFFF' foreground='#00ADD8'>0</span>]"
    fi
    printf "%s\n%s\n" "$ICON_PATH" "$indicator"
    if [ "$INVERT_MODE" = true ]; then
        tooltip_txt=$(cat << EOF
rofi-windows-task-view-mac-mission-control.sh
[non fav opened wins] x $wid_count
click to open rofi-windows-task-view-mac-mission-control.sh;
EOF
        )
        printf "\e[2J%s" "$tooltip_txt" 1>&2
    else
        tooltip_txt=$(cat << EOF
$SCRIPT_NAME
[$DISP_NM] x $wid_count
EOF
        )
        printf "\e[2J%s\n" "$tooltip_txt" 1>&2
    fi
}

WID_COUNT=$(get_wids | grep -c .)
print_indicator_and_tooltip "$WID_COUNT"
LAST_WID_COUNT="$WID_COUNT"

xprop -root -spy _NET_CLIENT_LIST 2>/dev/null | while read -r line; do
    WID_COUNT=$(get_wids | grep -c .)
    if [ "$WID_COUNT" != "$LAST_WID_COUNT" ]; then
        print_indicator_and_tooltip "$WID_COUNT"
        LAST_WID_COUNT="$WID_COUNT"
    fi
done
