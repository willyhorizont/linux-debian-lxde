#!/bin/bash

SCRIPT_NAME="toggle-float-tile.sh"

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" jq || exit 1
        ;;
    *)
        exit 0
        ;;
esac

enforce_single_float_in_cur_ws() {
    local keep_con_id="$1"
    local rules_json
    rules_json=$("$HOME/willyhorizont.github.io/linux-debian-lxde/i3/get-window-ignore-rules.sh")
    local tree_json
    tree_json=$(i3-msg -t get_tree)

    mapfile -t OTHER_FLOAT_IDS < <(echo "$tree_json" | jq -r -L "$HOME/willyhorizont.github.io/linux-debian-lxde" --argjson rules "$rules_json" --arg keep "$keep_con_id" '
        include "i3/win-utils";
        [.. | objects | select(.type == "workspace") | select(.. | objects | select(.focused == true))] | first |
        [.. | objects | select(.window != null and (.floating == "user_on" or .floating == "auto_on")) |
            select((.id | tostring) != $keep) |
            select(.window_properties.instance != "welcome-window" and .window_properties.instance != "idle-window") |
            select(is_ignored(.; $rules) | not) |
            .id
        ] | .[]
    ')

    for cid in "${OTHER_FLOAT_IDS[@]}"; do
        [ -n "$cid" ] && i3-msg "[con_id=$cid] floating disable" >/dev/null
    done
}

if [ "$1" = "--daemon" ]; then
    i3-msg -t subscribe -m '["window"]' 2>/dev/null | while read -r event; do
        CHANGE=$(echo "$event" | jq -r '.change // empty')
        case "$CHANGE" in
            new|floating)
                IS_FLOAT=$(echo "$event" | jq -r '.container.floating // empty')
                CON_ID=$(echo "$event" | jq -r '.container.id // empty')
                INST=$(echo "$event" | jq -r '.container.window_properties.instance // empty')
                if [[ "$IS_FLOAT" == "user_on" || "$IS_FLOAT" == "auto_on" ]] && [ -n "$CON_ID" ] && [ "$INST" != "welcome-window" ] && [ "$INST" != "idle-window" ]; then
                    enforce_single_float_in_cur_ws "$CON_ID"
                fi
                ;;
        esac
    done
    exit 0
fi

TREE_JSON=$(i3-msg -t get_tree)
CUR_INFO=$(echo "$TREE_JSON" | jq -r '.. | objects | select(.focused == true and .window != null) | "\(.id) \(.floating)"' | head -n 1)
[ -z "$CUR_INFO" ] && exit 0

CUR_ID=$(echo "$CUR_INFO" | awk '{print $1}')
CUR_FLOAT=$(echo "$CUR_INFO" | awk '{print $2}')

if [[ "$CUR_FLOAT" == "user_on" || "$CUR_FLOAT" == "auto_on" ]]; then
    i3-msg "[con_id=$CUR_ID] floating disable" >/dev/null
else
    enforce_single_float_in_cur_ws "$CUR_ID"
    i3-msg "[con_id=$CUR_ID] floating enable, move position center, focus" >/dev/null
fi
