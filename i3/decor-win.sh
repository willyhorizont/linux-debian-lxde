#!/bin/bash

SCRIPT_NAME="decor-win.sh"

if ! command -v jq >/dev/null 2>&1; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Error: missing dependencies [jq]"
    exit 1
fi

ACTIVE_FMT="  <span foreground='#CCFF00'>⬤</span>  <span foreground='#00ADD8'>⬤</span>  <span foreground='#FF1493'>⬤</span> | %title"
INACTIVE_FMT="%title"

i3-msg -q '[class=".*"] title_format "'"$INACTIVE_FMT"'"'
i3-msg -q '[con_id="__focused__"] title_format "'"$ACTIVE_FMT"'"'

PREV_ID=$(i3-msg -t get_tree | jq -r '.. | objects | select(.focused == true) | (.id | tostring)')

i3-msg -t subscribe -m '["window"]' 2>/dev/null | jq --unbuffered -r 'select(.change == "focus") | (.container.id | tostring)' | while read -r CUR_ID; do
    if [ -n "$PREV_ID" ] && [ "$PREV_ID" != "$CUR_ID" ]; then
        i3-msg -q "[con_id=\"$PREV_ID\"] title_format \"$INACTIVE_FMT\""
    fi
    i3-msg -q "[con_id=\"$CUR_ID\"] title_format \"$ACTIVE_FMT\""
    PREV_ID="$CUR_ID"
done
