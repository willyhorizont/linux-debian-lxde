#!/bin/bash

SCRIPT_NAME="rofi-windows-task-view-mac-mission-control.sh"

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool jq || exit 1
        ;;
    *)
        # LXDE|openbox or any EWMH compliant WM
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool || exit 1
        ;;
esac

switch_workspace() {
    local trgt_ws_nm="$1"
    if ! echo "$trgt_ws_nm" | grep -qE '^[1-9][0-9]*$'; then
        notify-send "[$SCRIPT_NAME]" "Error: invalid input!"
        exit 1
    fi
    case "$DESKTOP_SESSION" in
        i3)
            if [ "$MOV_WIN_MODE" = true ]; then
                i3-msg "[id=\"$TRGT_WIN_ID_DEC\"] move container to workspace number $trgt_ws_nm" >/dev/null
            elif [ "$MOV_WS_MODE" = true ]; then
                i3-msg "[workspace=\"$CUR_WS_NM\"] move container to workspace number $trgt_ws_nm" >/dev/null
            fi
            if [ "$STAY_CUR_WS" != true ]; then
                i3-msg workspace "$trgt_ws_nm" >/dev/null
            fi
            ;;
        *)
            # LXDE|openbox or any EWMH compliant WM
            case "$DESKTOP_SESSION" in
                LXDE|openbox)
                    "$HOME/willyhorizont.github.io/linux-debian-lxde/toggle-desktop.sh" --unshow >/dev/null 2>&1
                    ;;
            esac
            local ws_nms_len
            local trgt_ws_i
            trgt_ws_i=$((trgt_ws_nm - 1))
            ws_nms_len=$(xdotool get_num_desktops 2>/dev/null)
            if [ "$trgt_ws_i" -ge "${ws_nms_len:-1}" ]; then
                "$HOME/willyhorizont.github.io/linux-debian-lxde/set-num-ws.sh" $((trgt_ws_i + 1))
            fi
            if [ "$MOV_WIN_MODE" = true ]; then
                xdotool set_desktop_for_window "$TRGT_WIN_ID_DEC" "$trgt_ws_i"
            elif [ "$MOV_WS_MODE" = true ]; then
                while read -r WID_DEC; do
                    [ -n "$WID_DEC" ] && xdotool set_desktop_for_window "$WID_DEC" "$trgt_ws_i"
                done <<< "$CUR_WS_WIDS"
            fi
            if [ "$STAY_CUR_WS" != true ]; then
                xdotool set_desktop "$trgt_ws_i"
            fi
            ;;
    esac
}

rofi_win_pick() {
    local title="$1"
    local filter_ws_i="$2"

    WINS_RAW=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh")

    if [ -z "$WINS_RAW" ]; then
        notify-send "[$SCRIPT_NAME]" "Info: no any window found!"
        exit 0
    fi

    WS_NMS=$(xprop -root _NET_DESKTOP_NAMES 2>/dev/null | awk -F'"' '{for(i=2; i<=NF; i+=2) {gsub(/[^0-9]/, "", $i); print ($i != "" ? $i : "404")}}')

    ROFI_LIST=$(echo "$WINS_RAW" | awk -v ws_nms="$WS_NMS" -v filter_ws="$filter_ws_i" '
        BEGIN {
            split(ws_nms, ws_nms_arr, "\n");
        }
        {
            if (NF == 0 || $2 == -1) next;
            if (filter_ws != "" && $2 != filter_ws) next;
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

    ROFI_LIST="Back\n${ROFI_LIST}"

    ROFI_THEME="
        window { width: 90%; }
    "

    ROFI_INPUT=$(echo -e "$ROFI_LIST" | rofi -dmenu -i -p "$title" -theme-str "$ROFI_THEME")

    if [ -z "$ROFI_INPUT" ]; then
        exit 0
    fi

    if [ "$ROFI_INPUT" = "Back" ]; then
        echo "Back"
        exit 0
    fi

    TRGT_WIN_ID=$(echo "$ROFI_INPUT" | awk '{print $1}')

    if [ -z "$TRGT_WIN_ID" ]; then
        exit 0
    fi

    echo "$ROFI_INPUT"
}

IS_I3_MODE=false
MODE_SELECTED=false
GOTO_WS_MODE=false
MOV_WIN_MODE=false
MOV_CUR_WIN_MODE=false
STAY_CUR_WS=false
MOV_CUR_WS_WIN_MODE=false
MOV_WS_MODE=false
TRGT_WIN_ID_DEC=""
WIN_DATA=""
WIN_NM=""
WIN_META=""
FULL_NM=""
CUR_WS_NM=""
CUR_WS_WIDS=""

ACTION=""
TRGT_WS_NM=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --i3-mode)
            IS_I3_MODE=true
            shift
            ;;
        --goto-win)
            WIN_DATA=$(rofi_win_pick "[$SCRIPT_NAME] Go to Window")
            if [ "$WIN_DATA" = "Back" ]; then
                exec "$0"
            fi
            TRGT_WIN_ID_HEX=$(echo "$WIN_DATA" | awk '{print $1}')
            if [ -z "$TRGT_WIN_ID_HEX" ]; then
                exit 0
            fi
            xdotool windowactivate "$TRGT_WIN_ID_HEX" 2>/dev/null
            exit 0
            ;;
        --goto-ws)
            MODE_SELECTED=true
            GOTO_WS_MODE=true
            shift
            ;;
        --mov-win)
            MODE_SELECTED=true
            MOV_WIN_MODE=true
            WIN_DATA=$(rofi_win_pick "[$SCRIPT_NAME] Choose Window to Move")
            if [ "$WIN_DATA" = "Back" ]; then
                exec "$0"
            fi
            TRGT_WIN_ID_HEX=$(echo "$WIN_DATA" | awk '{print $1}')
            if [ -z "$TRGT_WIN_ID_HEX" ]; then
                exit 0
            fi
            TRGT_WIN_ID_DEC=$((TRGT_WIN_ID_HEX))
            WIN_META=$(echo "$WIN_DATA" | awk '{print $1 " " $3}')
            FULL_NM=$(echo "$WIN_DATA" | awk '{$1=$2=$3=""; sub(/^[ \t]+/, ""); print}')
            shift
            ;;
        --mov-cur-ws-win)
            MODE_SELECTED=true
            MOV_WIN_MODE=true
            MOV_CUR_WS_WIN_MODE=true
            local_cur_ws_i=$(xdotool get_desktop 2>/dev/null)
            WIN_DATA=$(rofi_win_pick "[$SCRIPT_NAME] Choose Window in Current Workspace to Move" "$local_cur_ws_i")
            if [ "$WIN_DATA" = "Back" ]; then
                exec "$0"
            fi
            TRGT_WIN_ID_HEX=$(echo "$WIN_DATA" | awk '{print $1}')
            if [ -z "$TRGT_WIN_ID_HEX" ]; then
                exit 0
            fi
            TRGT_WIN_ID_DEC=$((TRGT_WIN_ID_HEX))
            WIN_META=$(echo "$WIN_DATA" | awk '{print $1 " " $3}')
            FULL_NM=$(echo "$WIN_DATA" | awk '{$1=$2=$3=""; sub(/^[ \t]+/, ""); print}')
            shift
            ;;
        --mov-cur-win)
            MODE_SELECTED=true
            MOV_WIN_MODE=true
            MOV_CUR_WIN_MODE=true
            TRGT_WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
            if [ -z "$TRGT_WIN_ID_DEC" ]; then
                notify-send "[$SCRIPT_NAME]" "Error: active window not found!"
                exit 1
            fi
            OPEN_WINS_DATA=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh")
            TRGT_WIN_ID_HEX=$(printf "0x%08x" "$TRGT_WIN_ID_DEC" 2>/dev/null)
            WIN_DATA=$(echo "$OPEN_WINS_DATA" | awk -v widdec="$TRGT_WIN_ID_DEC" -v widhex="$TRGT_WIN_ID_HEX" 'tolower($1) == tolower(widdec) || tolower($1) == tolower(widhex) {print $0}')
            WIN_META=$(echo "$WIN_DATA" | awk '{print $1 " " $7}')
            FULL_NM=$(echo "$WIN_DATA" | awk '{$1=$2=$3=$4=$5=$6=$7=$8=""; sub(/^[ \t]+/, ""); print}')
            shift
            ;;
        --mov-cur-ws)
            MODE_SELECTED=true
            MOV_WS_MODE=true
            shift
            ;;
        --away)
            STAY_CUR_WS=true
            shift
            ;;
        --plus|--prev|--next)
            ACTION="$1"
            shift
            ;;
        --number)
            TRGT_WS_NM="$2"
            shift 2
            ;;
        *)
            echo "Usage: $0 [--i3-mode] [--goto-win] [--goto-ws [--plus | --prev | --next | --number N]] [--mov-win [--away] [--plus | --prev | --next | --number N]] [--mov-cur-win [--away] [--plus | --prev | --next | --number N]] [--mov-cur-ws-win [--away] [--plus | --prev | --next | --number N]] [--mov-cur-ws [--away] [--plus | --prev | --next | --number N]] [--plus] [--prev] [--next]"
            exit 1
            ;;
    esac
done

OPEN_WINS_DATA=${OPEN_WINS_DATA:-$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh")}
WS_NMS=$(xprop -root _NET_DESKTOP_NAMES 2>/dev/null | awk -F'"' '{for(i=2; i<=NF; i+=2) {gsub(/[^0-9]/, "", $i); print ($i != "" ? $i : "404")}}')
CUR_WS_I=$(xdotool get_desktop 2>/dev/null)

case "$DESKTOP_SESSION" in
    i3)
        CUR_WS_NM=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused==true).num')
        ;;
    *)
        # LXDE|openbox or any EWMH compliant WM
        CUR_WS_NM=$(echo "$WS_NMS" | awk -v ws_i="$CUR_WS_I" 'NR == ws_i + 1 {print $0}')
        ;;
esac
WS_NM="[${CUR_WS_NM}]"

CUR_WS_WIDS=$(echo "$OPEN_WINS_DATA" | awk -v ws="$CUR_WS_I" '$2 == ws {print $1}')

if [ "$MOV_WS_MODE" = true ] && [ -z "$CUR_WS_WIDS" ]; then
    exit 0
fi

case "$ACTION" in
    --plus)
        case "$DESKTOP_SESSION" in
            i3)
                TRGT_WS_NM=$(i3-msg -t get_workspaces | jq '[.[].num] | max + 1')
                ;;
            *)
                # LXDE|openbox or any EWMH compliant WM
                if [ "$IS_I3_MODE" = true ] || [ "$MOV_WIN_MODE" = true ] || [ "$MOV_WS_MODE" = true ]; then
                    CUR_WS_NUM=$(( CUR_WS_I + 1 ))
                    LS_WS_NM=$(echo "$OPEN_WINS_DATA" | awk '{print $2 + 1}')
                    MAX_OPEN_WINS_WS_NM=0
                    if [ -n "$LS_WS_NM" ]; then
                        MAX_OPEN_WINS_WS_NM=$(echo "$LS_WS_NM" | sort -nu | tail -n 1)
                    fi
                    if [ "$CUR_WS_NUM" -gt "$MAX_OPEN_WINS_WS_NM" ]; then
                        MAX_NON_EMPTY_OR_CUR_WS_NM=$CUR_WS_NUM
                    else
                        MAX_NON_EMPTY_OR_CUR_WS_NM=$MAX_OPEN_WINS_WS_NM
                    fi
                    if [ "$MAX_NON_EMPTY_OR_CUR_WS_NM" -lt 1 ]; then
                        MAX_NON_EMPTY_OR_CUR_WS_NM=1
                    fi
                    TRGT_WS_NM=$((MAX_NON_EMPTY_OR_CUR_WS_NM + 1))
                else
                    WS_NMS_LEN=$(xdotool get_num_desktops 2>/dev/null)
                    TRGT_WS_NM="$WS_NMS_LEN"
                fi
                ;;
        esac
        switch_workspace "$TRGT_WS_NM"
        exit 0
        ;;
    --prev|--next)
        case "$DESKTOP_SESSION" in
            i3)
                mapfile -t I3_WS_NUMS < <(i3-msg -t get_workspaces | jq -r '.[].num')
                I3_WS_LEN=${#I3_WS_NUMS[@]}
                I3_CUR_IDX=0
                for I in "${!I3_WS_NUMS[@]}"; do
                    if [ "${I3_WS_NUMS[$I]}" = "$CUR_WS_NM" ]; then
                        I3_CUR_IDX=$I
                        break
                    fi
                done
                if [ "$ACTION" = "--next" ]; then
                    I3_TRGT_IDX=$(( (I3_CUR_IDX + 1) % I3_WS_LEN ))
                else
                    I3_TRGT_IDX=$(( (I3_CUR_IDX - 1 + I3_WS_LEN) % I3_WS_LEN ))
                fi
                TRGT_WS_NM="${I3_WS_NUMS[$I3_TRGT_IDX]}"
                switch_workspace "$TRGT_WS_NM"
                ;;
            *)
                # LXDE|openbox or any EWMH compliant WM
                if [ "$IS_I3_MODE" = true ]; then
                    WS_NMS_LEN=$(xdotool get_num_desktops 2>/dev/null)
                    LS_WS_I=$(echo "$OPEN_WINS_DATA" | awk '{print $2}')
                    NON_EMPTY_AND_CUR_WS_I_LS=()
                    for ((I=0; I<WS_NMS_LEN; I++)); do
                        OPEN_WINS_COUNT=0
                        if [ -n "$LS_WS_I" ]; then
                            OPEN_WINS_COUNT=$(echo "$LS_WS_I" | awk -v trgt_ws_i="$I" '$1 == trgt_ws_i {c++} END {print c+0}')
                        fi
                        if [ "$OPEN_WINS_COUNT" -gt 0 ] || [ "$I" -eq "$CUR_WS_I" ]; then
                            NON_EMPTY_AND_CUR_WS_I_LS+=("$I")
                        fi
                    done
                    NON_EMPTY_AND_CUR_WS_I_LS_LEN=${#NON_EMPTY_AND_CUR_WS_I_LS[@]}
                    CUR_WS_I_NU=0
                    for I in "${!NON_EMPTY_AND_CUR_WS_I_LS[@]}"; do
                        if [ "${NON_EMPTY_AND_CUR_WS_I_LS[$I]}" -eq "$CUR_WS_I" ] 2>/dev/null; then
                            CUR_WS_I_NU=$I
                            break
                        fi
                    done
                    if [ "$ACTION" = "--next" ]; then
                        NON_EMPTY_AND_CUR_WS_I_LS_I=$(( (CUR_WS_I_NU + 1) % NON_EMPTY_AND_CUR_WS_I_LS_LEN ))
                    else
                        NON_EMPTY_AND_CUR_WS_I_LS_I=$(( (CUR_WS_I_NU - 1 + NON_EMPTY_AND_CUR_WS_I_LS_LEN) % NON_EMPTY_AND_CUR_WS_I_LS_LEN ))
                    fi
                    TRGT_WS_NM=$((${NON_EMPTY_AND_CUR_WS_I_LS[$NON_EMPTY_AND_CUR_WS_I_LS_I]} + 1))
                    switch_workspace "$TRGT_WS_NM"
                else
                    WS_NMS_LEN=$(xdotool get_num_desktops 2>/dev/null)
                    if [ "$ACTION" = "--next" ]; then
                        TRGT_WS_I=$(( (CUR_WS_I + 1) % WS_NMS_LEN ))
                    else
                        TRGT_WS_I=$(( (CUR_WS_I - 1 + WS_NMS_LEN) % WS_NMS_LEN ))
                    fi
                    TRGT_WS_NM=$((TRGT_WS_I + 1))
                    switch_workspace "$TRGT_WS_NM"
                fi
                ;;
        esac
        exit 0
        ;;
esac

if [ -n "$TRGT_WS_NM" ]; then
    if [ "$GOTO_WS_MODE" != true ] && [ "$MOV_WIN_MODE" != true ] && [ "$MOV_WS_MODE" != true ]; then
        notify-send "[$SCRIPT_NAME]" "Error: --number requires --goto-ws, --mov-win, --mov-cur-win, --mov-cur-ws-win, or --mov-cur-ws!"
        exit 1
    fi
    if ! echo "$TRGT_WS_NM" | grep -qE '^[1-9][0-9]*$'; then
        notify-send "[$SCRIPT_NAME]" "Error: invalid input!"
        exit 1
    fi
    switch_workspace "$TRGT_WS_NM"
    exit 0
fi

if [ -z "$WIN_META" ] && [ -z "$FULL_NM" ]; then
    TRGT_WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
    if [ -n "$TRGT_WIN_ID_DEC" ]; then
        TRGT_WIN_ID_HEX=$(printf "0x%08x" "$TRGT_WIN_ID_DEC" 2>/dev/null)
        WIN_DATA=$(echo "$OPEN_WINS_DATA" | awk -v widdec="$TRGT_WIN_ID_DEC" -v widhex="$TRGT_WIN_ID_HEX" 'tolower($1) == tolower(widdec) || tolower($1) == tolower(widhex) {print $0}')
        WIN_META=$(echo "$WIN_DATA" | awk '{print $1 " " $7}')
        FULL_NM=$(echo "$WIN_DATA" | awk '{$1=$2=$3=$4=$5=$6=$7=$8=""; sub(/^[ \t]+/, ""); print}')
    fi
fi

if [ -z "$WIN_NM" ]; then
    if [ ${#FULL_NM} -gt 43 ]; then
        SHORT_NM="${FULL_NM:0:20}...${FULL_NM: -20}"
    else
        SHORT_NM="$FULL_NM"
    fi
    WIN_NM="$WIN_META $SHORT_NM"
    WIN_NM="[${WIN_NM}]"
fi

MAIN_MENU_OPTIONS=(
    "Go to Workspace"
)

if [ -n "$OPEN_WINS_DATA" ]; then
    MAIN_MENU_OPTIONS+=(
        "Go to Window"
        "Move Window to Other Workspace"
        "Move Window Away to Other Workspace"
    )
    if [ -n "$WIN_DATA" ]; then
        MAIN_MENU_OPTIONS+=(
            "Move $WIN_NM to Workspace"
            "Move $WIN_NM Away to Workspace"
        )
    fi
    if [ -n "$CUR_WS_WIDS" ]; then
        MAIN_MENU_OPTIONS+=(
            "Move Window in Workspace $WS_NM to Other Workspace"
            "Move Window in Workspace $WS_NM Away to Other Workspace"
            "Move All Window in Workspace $WS_NM to Other Workspace"
            "Move All Window in Workspace $WS_NM Away to Other Workspace"
        )
    fi
fi

MAIN_MENU_OPTIONS+=(
    "New Workspace"
    "Next Workspace"
    "Previous Workspace"
)

if [ "$MODE_SELECTED" = false ]; then
    MAIN_MENU_CHOICE=$(printf "%s\n" "${MAIN_MENU_OPTIONS[@]}" | rofi -dmenu -p "$SCRIPT_NAME" -theme-str 'window { width: 90%; }')
    case "$MAIN_MENU_CHOICE" in
        "Go to Window")
            exec "$0" --goto-win
            ;;
        "Go to Workspace")
            exec "$0" --goto-ws
            ;;
        "Move Window to Other Workspace")
            exec "$0" --mov-win
            ;;
        "Move Window Away to Other Workspace")
            exec "$0" --mov-win --away
            ;;
        "Move $WIN_NM to Workspace")
            exec "$0" --mov-cur-win
            ;;
        "Move $WIN_NM Away to Workspace")
            exec "$0" --mov-cur-win --away
            ;;
        "Move Window in Workspace $WS_NM to Other Workspace")
            exec "$0" --mov-cur-ws-win
            ;;
        "Move Window in Workspace $WS_NM Away to Other Workspace")
            exec "$0" --mov-cur-ws-win --away
            ;;
        "Move All Window in Workspace $WS_NM to Other Workspace")
            exec "$0" --mov-cur-ws
            ;;
        "Move All Window in Workspace $WS_NM Away to Other Workspace")
            exec "$0" --mov-cur-ws --away
            ;;
        "New Workspace")
            exec "$0" --plus
            ;;
        "Next Workspace")
            exec "$0" --next
            ;;
        "Previous Workspace")
            exec "$0" --prev
            ;;
        *)
            exit 0
            ;;
    esac
fi

WS_LN=""
if [ -n "$WS_NMS" ]; then
    WS_LN=$(echo "$WS_NMS" | awk -v wins="$OPEN_WINS_DATA" '
        BEGIN {
            split(wins, win_lines, "\n");
            for (k in win_lines) {
                if (win_lines[k] == "") continue;
                split(win_lines[k], f, /[ \t]+/);
                if (f[2] != "" && f[2] != "-1") {
                    cnt[f[2] + 0]++;
                }
            }
        }
        {
            ws_nm = $0;
            ws_i = NR - 1;
            w_cnt = cnt[ws_i] + 0;
            printf "%s) %d windows\n", ws_nm, w_cnt;
        }
    ')
fi

ROFI_LIST="Back"
[ -n "$WS_LN" ] && ROFI_LIST="${ROFI_LIST}\n${WS_LN}"
AWAY_LBL=""
[ "$STAY_CUR_WS" = true ] && AWAY_LBL=" Away"
if [ "$MOV_WIN_MODE" = true ]; then
    PROMPT_MSG="[$SCRIPT_NAME] Move ${WIN_NM}${AWAY_LBL} to Workspace"
    ROFI_INPUT=$(echo -e "$ROFI_LIST" | rofi -dmenu -i -matching normal -p "$PROMPT_MSG" -theme-str 'window { width: 90%; }')
elif [ "$MOV_WS_MODE" = true ]; then
    PROMPT_MSG="[$SCRIPT_NAME] Move All Window in Workspace ${WS_NM}${AWAY_LBL} to Other Workspace"
    ROFI_INPUT=$(echo -e "$ROFI_LIST" | rofi -dmenu -i -matching normal -p "$PROMPT_MSG" -theme-str 'window { width: 90%; }')
else
    PROMPT_MSG="[$SCRIPT_NAME] Go to Workspace"
    ROFI_INPUT=$(echo -e "$ROFI_LIST" | rofi -dmenu -i -matching normal -p "$PROMPT_MSG" -theme-str 'window { width: 90%; }')
fi

if [ -z "$ROFI_INPUT" ]; then
    exit 0
elif [ "$ROFI_INPUT" = "Back" ]; then
    exec "$0"
fi

if [[ "$ROFI_INPUT" =~ ^([0-9]+)\) ]]; then
    TRGT_WS_NM="${BASH_REMATCH[1]}"
else
    TRGT_WS_NM="$ROFI_INPUT"
fi

if [ -z "$TRGT_WS_NM" ]; then
    exit 0
fi

switch_workspace "$TRGT_WS_NM"
