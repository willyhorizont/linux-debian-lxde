#!/bin/bash

SCRIPT_NAME="idle.sh"

trap 'echo "Exit signal received"; exit 0' SIGTERM SIGINT
PROC_PAT="[${SCRIPT_NAME:0:1}]${SCRIPT_NAME:1}"
if pgrep -f "$PROC_PAT" | grep -qvE "^($$|$PPID)$"; then
    echo "$0 already running!"
    exit 1
fi

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool xprintidle xwininfo jq || exit 1
        ;;
    *)
        # LXDE|openbox or any EWMH compliant WM
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool xprintidle || exit 1
        ;;
esac

CFG="$HOME/willyhorizont.github.io/.config/idle.conf"
CFG_DIR=$(dirname "$CFG")

DFLT_LOCKER="xtrlock"
DFLT_IDLE_SEC=120
DFLT_SHW_WIN="true"
DFLT_SHW_TUX="true"

FLAG_LOCKER=""
FLAG_IDLE=""
FLAG_WIN=""
FLAG_TUX=""

while [ "$#" -gt 0 ]; do
    case "$1" in
        --locker)
            if [ -n "$2" ]; then
                FLAG_LOCKER="$2"
                shift 2
            else
                echo "Error: Missing value for --locker!"
                exit 1
            fi
            ;;
        --idle-sec)
            if [ -n "$2" ] && echo "$2" | grep -qE '^[0-9]+$'; then
                FLAG_IDLE="$2"
                shift 2
            else
                echo "Error: Invalid --idle-sec value!"
                exit 1
            fi
            ;;
        --show-win)
            if [ -n "$2" ] && echo "$2" | grep -qE -i '^(true|false)$'; then
                FLAG_WIN=$(echo "$2" | tr '[:upper:]' '[:lower:]')
                shift 2
            else
                echo "Error: Invalid --show-win value!"
                exit 1
            fi
            ;;
        --show-tux)
            if [ -n "$2" ] && echo "$2" | grep -qE -i '^(true|false)$'; then
                FLAG_TUX=$(echo "$2" | tr '[:upper:]' '[:lower:]')
                shift 2
            else
                echo "Error: Invalid --show-tux value!"
                exit 1
            fi
            ;;
        *)
            echo "Usage: $SCRIPT_NAME [--locker <command>] [--idle-sec <seconds>] [--show-win <true|false>] [--show-tux <true|false>]"
            exit 1
            ;;
    esac
done

mkdir -p "$CFG_DIR"

if [ ! -f "$CFG" ]; then
    W_LOCKER=${FLAG_LOCKER:-$DFLT_LOCKER}
    W_IDLE=${FLAG_IDLE:-$DFLT_IDLE_SEC}
    W_WIN=${FLAG_WIN:-$DFLT_SHW_WIN}
    W_TUX=${FLAG_TUX:-$DFLT_SHW_TUX}

    if [[ "$W_WIN" == "true" ]]; then W_WIN_CAP="True"; else W_WIN_CAP="False"; fi
    if [[ "$W_TUX" == "true" ]]; then W_TUX_CAP="True"; else W_TUX_CAP="False"; fi

    cat << EOF > "$CFG"
locker_command = $W_LOCKER
idle_time_in_sec = $W_IDLE
show_window = $W_WIN_CAP
show_tux = $W_TUX_CAP
EOF
fi

CFG_LOCKER=$(grep -E '^locker_command[[:space:]]*=' "$CFG" | sed 's/[[:space:]]//g' | cut -d= -f2)
CFG_IDLE=$(grep -E '^idle_time_in_sec[[:space:]]*=' "$CFG" | sed 's/[[:space:]]//g' | cut -d= -f2)
CFG_WIN=$(grep -E '^show_window[[:space:]]*=' "$CFG" | sed 's/[[:space:]]//g' | cut -d= -f2 | tr '[:upper:]' '[:lower:]')
CFG_TUX=$(grep -E '^show_tux[[:space:]]*=' "$CFG" | sed 's/[[:space:]]//g' | cut -d= -f2 | tr '[:upper:]' '[:lower:]')

LOCKER_CMD=${FLAG_LOCKER:-${CFG_LOCKER:-$DFLT_LOCKER}}
IDLE_TM_SEC=${FLAG_IDLE:-${CFG_IDLE:-$DFLT_IDLE_SEC}}
SHOW_FASTFETCH_WIN=${FLAG_WIN:-${CFG_WIN:-$DFLT_SHW_WIN}}
SHOW_TUX=${FLAG_TUX:-${CFG_TUX:-$DFLT_SHW_TUX}}

echo "=================================="
echo " Locker Command    : $LOCKER_CMD"
echo " Idle Timeout      : $IDLE_TM_SEC sec"
echo " Show Window       : $SHOW_FASTFETCH_WIN"
echo " Show Tux          : $SHOW_TUX"
echo "=================================="

if [[ "$SHOW_FASTFETCH_WIN" == "true" ]]; then
    SHOW_FASTFETCH_WIN=true
else
    SHOW_FASTFETCH_WIN=false
fi

if [[ "$SHOW_TUX" == "true" ]]; then
    SHOW_TUX=true
else
    SHOW_TUX=false
fi

IDLE_TM_MS=$((IDLE_TM_SEC * 1000))

DID_IDLE_SHOW_DESKTOP=false

while true; do
    CUR_IDLE_MS=$(xprintidle 2>/dev/null)
    case "$DESKTOP_SESSION" in
        LXDE|openbox)
            CUR_ACTV_WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
            CUR_ACTV_WIN_ID_HEX=""
            IS_CUR_ACTV_WIN_MAXED=false
            if [ -n "$CUR_ACTV_WIN_ID_DEC" ]; then
                CUR_ACTV_WIN_ID_HEX=$(printf "0x%08x" "$CUR_ACTV_WIN_ID_DEC" 2>/dev/null)
                CUR_ACTV_WIN_STATE=$(xprop -id "$CUR_ACTV_WIN_ID_DEC" _NET_WM_STATE 2>/dev/null)
                [ -z "$CUR_ACTV_WIN_STATE" ] && CUR_ACTV_WIN_STATE=$(xprop -id "$CUR_ACTV_WIN_ID_HEX" _NET_WM_STATE 2>/dev/null)
                if echo "$CUR_ACTV_WIN_STATE" | grep -qE "MAXIMIZED_HORZ|MAXIMIZED_VERT" && ! echo "$CUR_ACTV_WIN_STATE" | grep -q "HIDDEN"; then
                    IS_CUR_ACTV_WIN_MAXED=true
                fi
            fi
            ;;
    esac
    ALL_WINS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
    FASTFETCH_WELCOME_WIN_ID_HEX=$(echo "$ALL_WINS" | awk '$7 == "welcome-window.XTerm" {print $1; exit}' 2>/dev/null)
    FASTFETCH_IDLE_WIN_ID_HEX=$(echo "$ALL_WINS" | awk '$7 == "idle-window.XTerm" {print $1; exit}' 2>/dev/null)
    if pgrep -x "xpenguins" >/dev/null; then TUX_ALIVE=true; else TUX_ALIVE=false; fi
    if [ "${CUR_IDLE_MS:-0}" -ge "$IDLE_TM_MS" ]; then IS_IDLE=true; else IS_IDLE=false; fi
    if pgrep -x "$LOCKER_CMD" >/dev/null; then IS_LOCKED=true; else IS_LOCKED=false; fi
    if pgrep -f ".*willyhorizont.*layout-win\.sh.*" >/dev/null 2>&1; then IS_LAYOUT_WIN_ALIVE=true; else IS_LAYOUT_WIN_ALIVE=false; fi
    IS_ACTION_OPEN_IDLE_WINDOW=false
    IS_ACTION_CLOSE_IDLE_WINDOW=false
    IS_ACTION_DEPLOY_TUX=false
    IS_ACTION_KILL_TUX=false
    if [[ true && \
        "$SHOW_FASTFETCH_WIN" == true && \
        -z "$FASTFETCH_IDLE_WIN_ID_HEX" && \
        ( "" || \
            "$IS_IDLE" == true || \
            "$IS_LOCKED" == true || \
        "" ) && \
        true ]]; then
        IS_ACTION_OPEN_IDLE_WINDOW=true
    fi
    if [[ true && \
        "$SHOW_FASTFETCH_WIN" == true && \
        -n "$FASTFETCH_IDLE_WIN_ID_HEX" && \
        "$CUR_IDLE_MS" -lt 1000 && \
        "$IS_LOCKED" == false && \
        true ]]; then
        IS_ACTION_CLOSE_IDLE_WINDOW=true
    fi
    case "$DESKTOP_SESSION" in
        LXDE|openbox)
            if [ "$IS_LAYOUT_WIN_ALIVE" = true ]; then
                if [[ true && \
                    "$SHOW_TUX" == true && \
                    "$TUX_ALIVE" == false && \
                    ( "" || \
                        "$IS_IDLE" == true || \
                        "$IS_LOCKED" == true || \
                        -n "$FASTFETCH_WELCOME_WIN_ID_HEX" || \
                        -n "$FASTFETCH_IDLE_WIN_ID_HEX" || \
                    "" ) && \
                    true ]]; then
                    IS_ACTION_DEPLOY_TUX=true
                fi
                if [[ true && \
                    "$SHOW_TUX" == true && \
                    "$TUX_ALIVE" == true && \
                    "$IS_IDLE" == false && \
                    "$IS_LOCKED" == false && \
                    -z "$FASTFETCH_WELCOME_WIN_ID_HEX" && \
                    -z "$FASTFETCH_IDLE_WIN_ID_HEX" && \
                    true ]]; then
                    IS_ACTION_KILL_TUX=true
                fi
            else
                if [[ true && \
                    "$SHOW_TUX" == true && \
                    "$TUX_ALIVE" == false && \
                    ( "" || \
                        "$IS_IDLE" == true || \
                        "$IS_LOCKED" == true || \
                        "$IS_CUR_ACTV_WIN_MAXED" == false || \
                    "" ) && \
                    true ]]; then
                    IS_ACTION_DEPLOY_TUX=true
                fi
                if [[ true && \
                    "$SHOW_TUX" == true && \
                    "$TUX_ALIVE" == true && \
                    "$IS_IDLE" == false && \
                    "$IS_LOCKED" == false && \
                    "$IS_CUR_ACTV_WIN_MAXED" == true && \
                    true ]]; then
                    IS_ACTION_KILL_TUX=true
                fi
            fi
            ;;
        i3|awesome)
            if [[ true && \
                "$SHOW_TUX" == true && \
                "$TUX_ALIVE" == false && \
                ( "" || \
                    "$IS_IDLE" == true || \
                    "$IS_LOCKED" == true || \
                    -n "$FASTFETCH_WELCOME_WIN_ID_HEX" || \
                    -n "$FASTFETCH_IDLE_WIN_ID_HEX" || \
                "" ) && \
                true ]]; then
                IS_ACTION_DEPLOY_TUX=true
            fi
            if [[ true && \
                "$SHOW_TUX" == true && \
                "$TUX_ALIVE" == true && \
                "$IS_IDLE" == false && \
                "$IS_LOCKED" == false && \
                -z "$FASTFETCH_WELCOME_WIN_ID_HEX" && \
                -z "$FASTFETCH_IDLE_WIN_ID_HEX" && \
                true ]]; then
                IS_ACTION_KILL_TUX=true
            fi
            ;;
        qtile)
            # COMING SOON
            ;;
        notion)
            # COMING SOON
            ;;
        *)
            # COMING SOON
            ;;
    esac
    case "$DESKTOP_SESSION" in
        awesome)
            CUR_WS_I=$(xdotool get_desktop 2>/dev/null)
            CUR_WS_VISIBLE_WINS=$(echo "$ALL_WINS" | "$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" --stdin | awk -v ws="$CUR_WS_I" '$2 == ws && !(\
                ($7 == "welcome-window.XTerm"       ) || \
                ($7 == "idle-window.XTerm"          ) || \
            false) {print $1}')
            ;;
    esac
    if [[ "$IS_ACTION_OPEN_IDLE_WINDOW" == true ]]; then
        echo "Closing welcome-window..."
        pkill -9 -f "xterm.*-name welcome-window" 2>/dev/null
        echo "Opening idle-window..."
        case "$DESKTOP_SESSION" in
            awesome)
                if [ -n "$CUR_WS_VISIBLE_WINS" ]; then
                    awesome-client 'toggle_show_desktop()' >/dev/null 2>&1
                    DID_IDLE_SHOW_DESKTOP=true
                fi
                ;;
        esac
        setsid -f xterm -name "idle-window" -geometry 88x33 -hold -e fastfetch </dev/null >/dev/null 2>&1
        while true; do
            if [ -n "$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh" | awk '$7 == "idle-window.XTerm" {print $0}' 2>/dev/null)" ]; then
                break
            fi
            sleep 0.2
        done
    fi
    if [[ "$IS_ACTION_DEPLOY_TUX" == true ]]; then
        echo "Deploying tux..."
        case "$DESKTOP_SESSION" in
            LXDE|openbox|awesome)
                xpenguins --nomenu --no-blood --no-angels --nodoublebuffer --ignorepopups --rectwin --delay 200 --penguins 8 --lift 50 >/dev/null 2>&1 &
                ;;
            i3)
                FASTFETCH_WIN_ID_HEX=""
                FASTFETCH_PARENT_WIN_ID_HEX=""
                if false; then
                    true
                elif [ -n "$FASTFETCH_WELCOME_WIN_ID_HEX" ]; then
                    FASTFETCH_WIN_ID_HEX="$FASTFETCH_WELCOME_WIN_ID_HEX"
                elif [ -n "$FASTFETCH_IDLE_WIN_ID_HEX" ]; then
                    FASTFETCH_WIN_ID_HEX="$FASTFETCH_IDLE_WIN_ID_HEX"
                fi
                [ -n "$FASTFETCH_WIN_ID_HEX" ] && FASTFETCH_PARENT_WIN_ID_HEX=$(xwininfo -id "$FASTFETCH_WIN_ID_HEX" -children 2>/dev/null | awk '/Parent window id:/ {print $4}')
                [ -n "$FASTFETCH_PARENT_WIN_ID_HEX" ] && xpenguins --nomenu --no-blood --no-angels --ignorepopups --rectwin --delay 200 --penguins 2 --lift 2 --theme "Penguins-Micro" --id "${FASTFETCH_PARENT_WIN_ID_HEX}" >/dev/null 2>&1 &
                ;;
            qtile)
                # COMING SOON
                ;;
            notion)
                # COMING SOON
                ;;
            *)
                # COMING SOON
                ;;
        esac
    fi
    if [[ "$IS_ACTION_CLOSE_IDLE_WINDOW" == true ]]; then
        echo "Closing idle-window..."
        pkill -9 -f "xterm.*-name idle-window" 2>/dev/null
        case "$DESKTOP_SESSION" in
            awesome)
                if [[ "$DID_IDLE_SHOW_DESKTOP" == true ]]; then
                    sleep 0.2
                    awesome-client 'toggle_show_desktop()' >/dev/null 2>&1
                    DID_IDLE_SHOW_DESKTOP=false
                fi
                ;;
        esac
    fi
    if [[ "$IS_ACTION_KILL_TUX" == true ]]; then
        echo "Killing tux..."
        pkill -9 -x "xpenguins" 2>/dev/null
    fi
    sleep 1
done
