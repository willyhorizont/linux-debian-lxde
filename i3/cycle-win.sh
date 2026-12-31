#!/bin/bash

SCRIPT_NAME="cycle-win.sh"

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" jq || exit 1
        ;;
esac

DIR="${1:---next}"
IGNORE_RULES_JSON=$("$HOME/willyhorizont.github.io/linux-debian-lxde/i3/get-window-ignore-rules.sh")
TREE_JSON=$(i3-msg -t get_tree)

mapfile -t WIN_IDS < <(echo "$TREE_JSON" | jq -r -L "$HOME/willyhorizont.github.io/linux-debian-lxde" --argjson rules "$IGNORE_RULES_JSON" '
    include "i3/win-utils";
    [.. | objects | select(.type == "workspace")] |
    sort_by(.num) |
    [ .[] | .. | objects | select(.window != null) |
        select(is_ignored(.; $rules) | not) |
        .id
    ] | .[]
')

TOTAL=${#WIN_IDS[@]}
[ "$TOTAL" -le 1 ] && exit 0

CUR_ID=$(echo "$TREE_JSON" | jq -r '.. | objects | select(.focused == true and .window != null) | .id' | head -n 1)

CUR_IDX=-1
for i in "${!WIN_IDS[@]}"; do
    if [ "${WIN_IDS[$i]}" = "$CUR_ID" ]; then
        CUR_IDX=$i
        break
    fi
done

if [ "$CUR_IDX" -lt 0 ]; then
    [ "$DIR" = "--prev" ] && NEXT_IDX=$((TOTAL - 1)) || NEXT_IDX=0
elif [ "$DIR" = "--prev" ]; then
    NEXT_IDX=$(( (CUR_IDX - 1 + TOTAL) % TOTAL ))
else
    NEXT_IDX=$(( (CUR_IDX + 1) % TOTAL ))
fi

i3-msg "[con_id=${WIN_IDS[$NEXT_IDX]}] focus" >/dev/null
