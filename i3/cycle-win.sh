#!/bin/bash

SCRIPT_NAME="cycle-win.sh"

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" jq || exit 1
        ;;
esac

DIR="${1:---next}"

TREE_JSON=$(i3-msg -t get_tree)

mapfile -t WIN_IDS < <(echo "$TREE_JSON" | jq -r '[.. | objects | select(.type == "workspace") | select(.. | objects | select(.focused == true))] | first | [.. | objects | select(.window != null and .window_type != "desktop") | .id] | .[]')

TOTAL=${#WIN_IDS[@]}
[ "$TOTAL" -le 1 ] && exit 0

CUR_ID=$(echo "$TREE_JSON" | jq -r '.. | objects | select(.focused == true and .window != null) | .id' | head -n 1)

CUR_IDX=0
for i in "${!WIN_IDS[@]}"; do
    if [ "${WIN_IDS[$i]}" = "$CUR_ID" ]; then
        CUR_IDX=$i
        break
    fi
done

if [ "$DIR" = "--prev" ]; then
    NEXT_IDX=$(( (CUR_IDX - 1 + TOTAL) % TOTAL ))
else
    NEXT_IDX=$(( (CUR_IDX + 1) % TOTAL ))
fi

i3-msg "[con_id=${WIN_IDS[$NEXT_IDX]}] focus" >/dev/null
