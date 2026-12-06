#!/bin/bash

F=$(grep -rli --include="*.desktop" "$1" /usr/share/applications ~/.local/share/applications 2>/dev/null)

if [ -n "$F" ]; then
    grep -HnE "^(NoDisplay|Hidden|OnlyShowIn|Exec|Name|Icon)=" $F
else
    echo "File .desktop for '$1' not found."
fi
