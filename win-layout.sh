#!/bin/bash

SCRIPT_NAME="win-layout.sh"

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" inotifywait jq || exit 1
        CMD_CLICK="$HOME/willyhorizont.github.io/linux-debian-lxde/i3/layout-win.sh --next"
        ;;
    awesome)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" xprop || exit 1
        CMD_CLICK="awesome-client 'require(\"awful\").layout.inc(1)'"
        ;;
    *)
        # LXDE|openbox or any EWMH compliant WM
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" inotifywait || exit 1
        CMD_CLICK="$HOME/willyhorizont.github.io/linux-debian-lxde/layout-win.sh --next"
        ;;
esac

declare -A ALL_MODES
ALL_MODES=(
    ["tint2"]="tint2"
    ["xfce4-panel"]="xfce4-panel"
)

MODE="${ALL_MODES["tint2"]}"
GENMON_ID=""
PREF="["
SUFF="]"
VAL_BG="#FF1493"
VAL_FG="#000000"
USE_PANGO=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --mode)
            if [[ -n "$2" && -n "${ALL_MODES["$2"]}" ]]; then
                MODE="${ALL_MODES["$2"]}"
            fi
            shift 2
            ;;
        --genmon-id) GENMON_ID="$2";  shift 2 ;;
        --pref)      PREF="$2";       shift 2 ;;
        --suff)      SUFF="$2";       shift 2 ;;
        --val-bg)    VAL_BG="$2";     shift 2 ;;
        --val-fg)    VAL_FG="$2";     shift 2 ;;
        --pango)     USE_PANGO=true;  shift ;;
        *)                            shift ;;
    esac
done

get_layout_stat() {
    LAYOUT_NM="floating"
    case "$DESKTOP_SESSION" in
        i3)
            if [ -f "/tmp/i3-win-layout.state" ]; then
                LAYOUT_NM=$(cat "/tmp/i3-win-layout.state" 2>/dev/null)
                : "${LAYOUT_NM:=dwindle}"
            elif pgrep -f ".*willyhorizont.*layout-win\.sh.*" >/dev/null 2>&1; then
                LAYOUT_NM="dwindle"
            else
                LAYOUT_NM=$(i3-msg -t get_tree 2>/dev/null | jq -r '[.. | objects | select(.type == "workspace") | select(.. | objects | select(.focused == true))] | first | .layout // "splith"')
            fi
            ;;
        awesome)
            local raw_lyt
            raw_lyt=$(awesome-client 'return require("awful").layout.getname(require("awful").layout.get(require("awful").screen.focused()))' 2>/dev/null | awk -F'"' '{print $2}')
            LAYOUT_NM="${raw_lyt:-tile}"
            ;;
        *)
            # LXDE|openbox or any EWMH compliant WM
            if [ -f "/tmp/ewmh-win-layout.state" ]; then
                LAYOUT_NM=$(cat "/tmp/ewmh-win-layout.state" 2>/dev/null)
                : "${LAYOUT_NM:=master-stack}"
            elif pgrep -f ".*willyhorizont.*layout-win\.sh.*" >/dev/null 2>&1; then
                LAYOUT_NM="master-stack"
            else
                LAYOUT_NM="floating"
            fi
            ;;
    esac
}

OUT_TXT=""
format_out() {
    OUT_TXT=""
    local val="$1"
    if $USE_PANGO; then
        OUT_TXT="${OUT_TXT}<span background='$VAL_BG' foreground='$VAL_FG'>${PREF}</span>"
        OUT_TXT="${OUT_TXT}<span background='$VAL_BG' foreground='$VAL_FG'> ${val} </span>"
        OUT_TXT="${OUT_TXT}<span background='$VAL_BG' foreground='$VAL_FG'>${SUFF}</span>"
    else
        OUT_TXT="${PREF} ${val} ${SUFF}"
    fi
}

print_indicator() {
    get_layout_stat
    format_out "$LAYOUT_NM"
    local tooltip_txt
    tooltip_txt=$(cat << EOF
${SCRIPT_NAME}
click to cycle next win layout
EOF
    )
    if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
        echo "<txt>${OUT_TXT}</txt>"
        echo "<txtclick>$CMD_CLICK</txtclick>"
        echo "<tool>$tooltip_txt</tool>"
    else
        echo "${OUT_TXT}"
        printf "\e[2J%s\n" "$tooltip_txt" 1>&2
    fi
}

print_indicator

if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
    [ -z "$GENMON_ID" ] && exit 0
    case "$DESKTOP_SESSION" in
        i3)
            pgrep -f ".*inotifywait.*i3-win-layout\.state.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*" >/dev/null && exit 0
            setsid -f bash -c 'stdbuf -oL inotifywait -m -q -e modify,create,moved_to --format "%f" /tmp 2>/dev/null | while read -r f; do [ "$f" = "i3-win-layout.state" ] && pgrep -x "xfce4-panel" >/dev/null && xfce4-panel --plugin-event="$1:refresh:bool:true" >/dev/null 2>&1; done' _ "$GENMON_ID" >/dev/null 2>&1
            ;;
        *)
            pgrep -f ".*inotifywait.*ewmh-win-layout\.state.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*" >/dev/null && exit 0
            setsid -f bash -c 'stdbuf -oL inotifywait -m -q -e modify,create,moved_to --format "%f" /tmp 2>/dev/null | while read -r f; do [ "$f" = "ewmh-win-layout.state" ] && pgrep -x "xfce4-panel" >/dev/null && xfce4-panel --plugin-event="$1:refresh:bool:true" >/dev/null 2>&1; done' _ "$GENMON_ID" >/dev/null 2>&1
            ;;
    esac
    exit 0
fi

case "$DESKTOP_SESSION" in
    i3)
        stdbuf -oL inotifywait -m -q -e modify,create,moved_to --format "%f" /tmp 2>/dev/null | while read -r f; do
            [ "$f" = "i3-win-layout.state" ] && print_indicator
        done
        ;;
    awesome)
        stdbuf -oL xprop -root -spy _NET_CURRENT_DESKTOP 2>/dev/null | while read -r _; do
            print_indicator
        done
        ;;
    *)
        stdbuf -oL inotifywait -m -q -e modify,create,moved_to --format "%f" /tmp 2>/dev/null | while read -r f; do
            [ "$f" = "ewmh-win-layout.state" ] && print_indicator
        done
        ;;
esac
