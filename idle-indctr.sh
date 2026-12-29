#!/bin/bash

SCRIPT_NAME="idle-indctr.sh"

CMD_CLICK="x-terminal-emulator -e $HOME/willyhorizont.github.io/linux-debian-lxde/idle-mgr.sh"

declare -A ALL_MODES
ALL_MODES=(
    ["tint2"]="tint2"
    ["xfce4-panel"]="xfce4-panel"
)

MODE="${ALL_MODES["tint2"]}"
GENMON_ID=""
USE_PANGO=false
USE_DARK=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --mode)
            if [[ -n "$2" && -n "${ALL_MODES["$2"]}" ]]; then
                MODE="${ALL_MODES["$2"]}"
            fi
            shift 2
            ;;
        --genmon-id) GENMON_ID="$2";  shift 2 ;;
        --pango)     USE_PANGO=true;  shift ;;
        --dark)      USE_DARK=true;   shift ;;
        *)                            shift ;;
    esac
done

TOOLTIP_TXT=$(cat << EOF
$SCRIPT_NAME
click to open idle-mgr.sh
EOF
)

OUT_TXT=""
format_out() {
    local val="$1"
    if $USE_PANGO; then
        if $USE_DARK; then
            OUT_TXT=""
            OUT_TXT="${OUT_TXT}<span background='#000000' foreground='#CCFF00'>${val}</span>"
        else
            OUT_TXT=""
            OUT_TXT="${OUT_TXT}<span background='#FFFFFF' foreground='#000000'>${val}</span>"
        fi
    else
        OUT_TXT="${val}"
    fi
}

print_indicator() {
    case "$DESKTOP_SESSION" in
        LXDE|openbox|i3|awesome)
            if pgrep -x "xpenguins" >/dev/null; then
                if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
                    echo "<txt></txt>"
                    echo "<tool></tool>"
                else
                    format_out ""
                    echo "${OUT_TXT}"
                    printf "\e[2J\n" 1>&2
                fi
            else
                format_out "🐧"
                if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
                    echo "<txt>${OUT_TXT}</txt>"
                    echo "<txtclick>$CMD_CLICK</txtclick>"
                    echo "<tool>$TOOLTIP_TXT</tool>"
                else
                    echo "${OUT_TXT}"
                    printf "\e[2J%s\n" "$TOOLTIP_TXT" 1>&2
                fi
            fi
            ;;
        *)
            if pgrep -x "xpenguins" >/dev/null; then
                if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
                    echo "<txt></txt>"
                    echo "<tool></tool>"
                else
                    format_out ""
                    echo "${OUT_TXT}"
                    printf "\e[2J\n" 1>&2
                fi
            fi
            ;;
    esac
}

print_indicator

case "$DESKTOP_SESSION" in
    LXDE|openbox|i3|awesome)
        ;;
    *)
        exit 0
        ;;
esac

if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
    [ -z "$GENMON_ID" ] && exit 0
    pgrep -f ".*pidwait.*xpenguins.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*" >/dev/null && exit 0
    setsid -f bash -c 'while true; do { pgrep -x "xpenguins" >/dev/null && pidwait -x "xpenguins" 2>/dev/null || sleep 1; }; pgrep -x "xfce4-panel" >/dev/null && xfce4-panel --plugin-event="$1:refresh:bool:true" >/dev/null 2>&1; done' _ "$GENMON_ID" >/dev/null 2>&1
    exit 0
fi

while true; do
    if pgrep -x "xpenguins" >/dev/null; then
        pidwait -x "xpenguins" 2>/dev/null
        print_indicator
    else
        sleep 1
        print_indicator
    fi
done
