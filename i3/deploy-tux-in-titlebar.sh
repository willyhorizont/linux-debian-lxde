#!/bin/bash

SCRIPT_NAME="deploy-tux-in-titlebar.sh"

pkill -x xpenguins >/dev/null 2>&1
WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
WIN_ID_HEX=$(printf "0x%08llx" "$WIN_ID_DEC" 2>/dev/null || printf "0x%08x" "$WIN_ID_DEC" 2>/dev/null)
i3-msg border normal 2 >/dev/null 2>&1
xpenguins --nomenu --no-blood --no-angels --ignorepopups --rectwin --delay 1000 --penguins 4 --lift 2 --theme "Penguins-Micro" --id "$(xwininfo -id $WIN_ID_HEX -children | awk '/Parent window id:/ {printf "0x%08x\n", strtonum($4)}')" >/dev/null 2>&1 &
