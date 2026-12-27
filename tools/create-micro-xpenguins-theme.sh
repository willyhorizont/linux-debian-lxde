#!/bin/bash

DEST="$HOME/.xpenguins/themes/Penguins-Micro"

rm -rf "$DEST"
mkdir -p "$HOME/.xpenguins/themes"
cp -r /usr/share/xpenguins/themes/Penguins "$DEST"

mogrify -sample 50% "$DEST"/*.xpm

awk '{
    for (i=1; i<NF; i++) {
        if ($i == "width" || $i == "height" || $i == "x" || $i == "y" || $i == "dx" || $i == "dy") {
            next_val = $(i+1)
            if (next_val ~ /^-?[0-9]+$/) {
                val = int(next_val / 2)
                if (val == 0 && next_val != 0) val = (next_val > 0 ? 1 : -1)
                $(i+1) = val
            }
        }
    }
    print
}' "$DEST/config" > "$DEST/config.tmp" && mv "$DEST/config.tmp" "$DEST/config"
