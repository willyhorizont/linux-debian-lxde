#!/bin/bash

SCRIPT_NAME="rofi-windows-task-view-mac-mission-control.sh"

PRINT_MODE=false
TITLE="$SCRIPT_NAME"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --print)
            PRINT_MODE=true
            shift
            ;;
        --title)
            TITLE=$2
            shift 2
            ;;
        *)
            echo "Usage: $0 [--print] [--title title]"
            exit 1
            ;;
    esac
done

WINS_RAW=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh")

if [ -z "$WINS_RAW" ]; then
    notify-send "[$SCRIPT_NAME]" "Info: no any window found!"
    exit 0
fi

WS_NMS=$(xprop -root _NET_DESKTOP_NAMES 2>/dev/null | awk -F'"' '{for(i=2; i<=NF; i+=2) {gsub(/[^0-9]/, "", $i); print ($i != "" ? $i : "404")}}')

ROFI_LIST=$(echo "$WINS_RAW" | awk -v ws_nms="$WS_NMS" '
    BEGIN {
        split(ws_nms, ws_nms_arr, "\n");
    }
    {
        if (NF == 0 || $2 == -1) next;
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
            fmt = sprintf("%%s   %%s   %%-%ds   %%s\n", max_7)
            printf fmt, win_id, ws, wm_classes[j], title
        }
    }
' | sort -V -k2)

if [ -z "$ROFI_LIST" ]; then
    notify-send "[$SCRIPT_NAME]" "Info: no any window found!"
    exit 0
fi

if [[ "$TITLE" == *"wrkspc-mgr.sh"* ]]; then
    ROFI_LIST="Back\n${ROFI_LIST}"
fi

ROFI_THEME="
    window { width: 90%; }
"

ROFI_INPUT=$(echo -e "$ROFI_LIST" | rofi -dmenu -i -p "$TITLE" -theme-str "$ROFI_THEME")

if [ -z "$ROFI_INPUT" ]; then
    exit 0
fi

if [[ "$TITLE" == *"wrkspc-mgr.sh"* ]] && [ "$ROFI_INPUT" = "Back" ]; then
    echo "Back"
    exit 0
fi

TRGT_WIN_ID=$(echo "$ROFI_INPUT" | awk '{print $1}')

if [ -z "$TRGT_WIN_ID" ]; then
    exit 0
fi

if [ "$PRINT_MODE" = false ]; then
    xdotool windowactivate "$TRGT_WIN_ID" 2>/dev/null
fi

PRINT_OUTPUT=$(echo "$ROFI_INPUT" | awk '{print $0}')
echo "$PRINT_OUTPUT"
