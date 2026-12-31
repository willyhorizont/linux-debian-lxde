#!/bin/bash

SCRIPT_NAME="layout-win.sh"

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" jq || exit 1
        ;;
    *)
        exit 0
        ;;
esac

STATE_FILE="/tmp/i3-layout-win.state"
LAYOUTS=("dwindle" "spiral" "master-stack" "tabbed" "stacking")

get_cur_layout() {
    if [ -f "$STATE_FILE" ]; then
        local val
        val=$(cat "$STATE_FILE" 2>/dev/null)
        for l in "${LAYOUTS[@]}"; do
            [ "$l" = "$val" ] && echo "$l" && return
        done
    fi
    echo "dwindle"
}

IGNORE_RULES_JSON=$("$HOME/willyhorizont.github.io/linux-debian-lxde/i3/get-window-ignore-rules.sh")
LAST_SIG=""
IS_REBUILDING=false

get_cur_ws_state() {
    local tree_json
    tree_json=$(i3-msg -t get_tree 2>/dev/null)
    [ -z "$tree_json" ] && return

    echo "$tree_json" | jq -r -L "$HOME/willyhorizont.github.io/linux-debian-lxde" --argjson rules "$IGNORE_RULES_JSON" '
        include "i3/win-utils";

        def is_valid_win($w):
            ($w.window != null) and
            ($w.floating == "user_off" or $w.floating == "auto_off") and
            (($w.window_properties.instance // "") != "welcome-window") and
            (($w.window_properties.instance // "") != "idle-window") and
            is_whitelisted(($w.window_properties.instance // ""); ($w.window_properties.class // "")) and
            (is_ignored($w; $rules) | not);

        ([.. | objects | select(.type == "workspace") | select(.. | objects | select(.focused == true))] | first) as $ws |
        if $ws == null then empty else
            ([$ws | .. | objects | select(is_valid_win(.)) | .id]) as $ids |
            ([$ws | .. | objects | select(.focused == true and is_valid_win(.)) | .id] | first // 0) as $foc |
            "\($ws.name)|\($foc)|\($ids | join(" "))"
        end
    ' | head -n 1
}

flatten_wins() {
    local i
    for ((i = 0; i < ${#WINS[@]}; i++)); do
        i3-msg "[con_id=${WINS[$i]}] focus, layout splith" >/dev/null 2>&1
    done
    for ((i = 1; i < ${#WINS[@]}; i++)); do
        i3-msg "[con_id=${WINS[$i]}] focus, move right" >/dev/null 2>&1
    done
}

rebuild_layout() {
    local force="${1:-false}"
    [ "$IS_REBUILDING" = true ] && return

    local state
    state=$(get_cur_ws_state)
    [ -z "$state" ] && return

    local ws_name foc_id ids_str
    ws_name=$(echo "$state" | cut -d'|' -f1)
    foc_id=$(echo "$state" | cut -d'|' -f2)
    ids_str=$(echo "$state" | cut -d'|' -f3)

    local mode
    mode=$(get_cur_layout)
    local sig="${ws_name}:${mode}:${ids_str}"
    if [ "$force" != "true" ] && [ "$sig" = "$LAST_SIG" ]; then
        return
    fi

    read -ra WINS <<< "$ids_str"
    local n=${#WINS[@]}

    if [ "$n" -eq 0 ]; then
        LAST_SIG="$sig"
        return
    fi

    if [ "$n" -eq 1 ]; then
        LAST_SIG="$sig"
        case "$mode" in
            tabbed)   i3-msg "[con_id=${WINS[0]}] focus, layout tabbed" >/dev/null 2>&1 ;;
            stacking) i3-msg "[con_id=${WINS[0]}] focus, layout stacking" >/dev/null 2>&1 ;;
            *)        i3-msg "[con_id=${WINS[0]}] focus, split h" >/dev/null 2>&1 ;;
        esac
        return
    fi

    IS_REBUILDING=true
    flatten_wins

    case "$mode" in
        dwindle)
            local i
            for ((i = 1; i < n; i++)); do
                local prev_id="${WINS[$((i - 1))]}"
                local cur_id="${WINS[$i]}"
                local split_dir="v"
                [ $((i % 2)) -eq 1 ] && split_dir="h"
                i3-msg "[con_id=${prev_id}] focus, split ${split_dir}, mark --add _lw_tgt; [con_id=${cur_id}] move to mark _lw_tgt; unmark _lw_tgt" >/dev/null 2>&1
            done
            local last_id="${WINS[$((n - 1))]}"
            local next_split="v"
            [ $((n % 2)) -eq 1 ] && next_split="h"
            i3-msg "[con_id=${last_id}] focus, split ${next_split}" >/dev/null 2>&1
            ;;

        spiral)
            local i
            for ((i = 1; i < n; i++)); do
                local prev_id="${WINS[$((i - 1))]}"
                local cur_id="${WINS[$i]}"
                local mod=$((i % 4))
                case "$mod" in
                    1)
                        i3-msg "[con_id=${prev_id}] focus, split h, mark --add _lw_tgt; [con_id=${cur_id}] move to mark _lw_tgt; unmark _lw_tgt" >/dev/null 2>&1
                        ;;
                    2)
                        i3-msg "[con_id=${prev_id}] focus, split v, mark --add _lw_tgt; [con_id=${cur_id}] move to mark _lw_tgt; unmark _lw_tgt" >/dev/null 2>&1
                        ;;
                    3)
                        i3-msg "[con_id=${prev_id}] focus, split h, mark --add _lw_tgt; [con_id=${cur_id}] move to mark _lw_tgt, move left; unmark _lw_tgt" >/dev/null 2>&1
                        ;;
                    0)
                        i3-msg "[con_id=${prev_id}] focus, split v, mark --add _lw_tgt; [con_id=${cur_id}] move to mark _lw_tgt, move up; unmark _lw_tgt" >/dev/null 2>&1
                        ;;
                esac
            done
            ;;

        master-stack)
            i3-msg "[con_id=${WINS[0]}] focus, split h, mark --add _lw_tgt; [con_id=${WINS[1]}] move to mark _lw_tgt; unmark _lw_tgt" >/dev/null 2>&1
            local i
            for ((i = 2; i < n; i++)); do
                local prev_id="${WINS[$((i - 1))]}"
                local cur_id="${WINS[$i]}"
                i3-msg "[con_id=${prev_id}] focus, split v, mark --add _lw_tgt; [con_id=${cur_id}] move to mark _lw_tgt; unmark _lw_tgt" >/dev/null 2>&1
            done
            ;;

        tabbed|stacking)
            i3-msg "[con_id=${WINS[0]}] focus, layout ${mode}" >/dev/null 2>&1
            local i
            for ((i = 1; i < n; i++)); do
                i3-msg "[con_id=${WINS[0]}] focus, mark --add _lw_tgt; [con_id=${WINS[$i]}] move to mark _lw_tgt; unmark _lw_tgt" >/dev/null 2>&1
            done
            ;;
    esac

    if [ "${foc_id:-0}" -gt 0 ]; then
        i3-msg "[con_id=${foc_id}] focus" >/dev/null 2>&1
    fi

    local new_state
    new_state=$(get_cur_ws_state)
    if [ -n "$new_state" ]; then
        LAST_SIG="$(echo "$new_state" | cut -d'|' -f1):${mode}:$(echo "$new_state" | cut -d'|' -f3)"
    else
        LAST_SIG="$sig"
    fi

    IS_REBUILDING=false
}

if [ "$1" = "--next" ] || [ "$1" = "--prev" ]; then
    CUR_MODE=$(get_cur_layout)
    TOTAL=${#LAYOUTS[@]}
    CUR_IDX=0
    for i in "${!LAYOUTS[@]}"; do
        if [ "${LAYOUTS[$i]}" = "$CUR_MODE" ]; then
            CUR_IDX=$i
            break
        fi
    done
    if [ "$1" = "--prev" ]; then
        NEXT_IDX=$(( (CUR_IDX - 1 + TOTAL) % TOTAL ))
    else
        NEXT_IDX=$(( (CUR_IDX + 1) % TOTAL ))
    fi
    echo "${LAYOUTS[$NEXT_IDX]}" > "$STATE_FILE"
    rebuild_layout "true"
    exit 0
fi

rebuild_layout "false"

i3-msg -t subscribe -m '["window", "workspace"]' 2>/dev/null | while read -r event; do
    CHANGE=$(echo "$event" | jq -r '.change // empty')
    case "$CHANGE" in
        new|close|move|floating|focus)
            sleep 0.08
            rebuild_layout "false"
            ;;
    esac
done
