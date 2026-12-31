#!/bin/bash

IGNORE_FILE="$HOME/willyhorizont.github.io/.config/i3/.windowignore"
[ ! -f "$IGNORE_FILE" ] && IGNORE_FILE="$HOME/willyhorizont.github.io/.config/.windowignore"

if [ ! -f "$IGNORE_FILE" ]; then
    echo "[]"
    exit 0
fi

awk -f "$HOME/willyhorizont.github.io/linux-debian-lxde/parse-windowignore-json.awk" "$IGNORE_FILE"
