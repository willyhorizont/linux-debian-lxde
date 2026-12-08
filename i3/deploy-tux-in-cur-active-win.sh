#!/bin/bash

pkill -x xpenguins >/dev/null 2>&1
WIN_ID_DEC=$(xdotool getactivewindow 2>/dev/null)
WIN_ID_HEX=$(printf "0x%08llx" "$WIN_ID_DEC" 2>/dev/null || printf "0x%08x" "$WIN_ID_DEC" 2>/dev/null)
i3-msg border normal 2 >/dev/null 2>&1
xpenguins --nomenu --id "$(xwininfo -id $WIN_ID_HEX -children | awk '/Parent window id:/ {printf "0x%08x\n", strtonum($4)}')" &
