#!/bin/bash

if ! command -v wmctrl >/dev/null 2>&1; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[get-open-wins.sh] Error: missing dependencies [wmctrl]"
    exit 1
fi

WINDOW_IGNORE_FILE="$HOME/willyhorizont.github.io/.config/.windowignore"

case "$DESKTOP_SESSION" in
    LXDE|openbox)
        WINDOW_IGNORE_FILE="$HOME/willyhorizont.github.io/.config/.windowignore"
        ;;
    i3)
        WINDOW_IGNORE_FILE="$HOME/willyhorizont.github.io/.config/i3/.windowignore"
        ;;
    awesome)
        WINDOW_IGNORE_FILE="$HOME/willyhorizont.github.io/.config/awesome/.windowignore"
        ;;
    *)
        WINDOW_IGNORE_FILE="$HOME/willyhorizont.github.io/.config/.windowignore"
        ;;
esac

USE_STDIN=false
[ "$1" = "--stdin" ] && USE_STDIN=true

get_open_wins_data() {
    local cmd
    if [ "$USE_STDIN" = true ]; then
        cmd="cat"
    else
        cmd="$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh"
    fi
    if [ ! -f "$WINDOW_IGNORE_FILE" ]; then
        $cmd
        return 0
    fi
    $cmd | awk -v ignore_file="$WINDOW_IGNORE_FILE" '
        BEGIN {
            while ((getline < ignore_file) > 0) {
                gsub(/^[ \t]+|[ \t]+$/, "");
                if ($0 == "" || $0 ~ /^#/) continue;
                win_class = $1;
                sub(/^[^ \t]+[ \t]*/, "");
                title = $0;
                if (title != "") {
                    ignore_class_and_title[win_class] = title;
                } else {
                    ignore_class[win_class] = 1;
                }
            }
            close(ignore_file);
        }
        {
            if (NF == 0 || $2 == -1) next;
            cur_class = $7;
            cur_title = "";
            for(i=9; i<=NF; i++) {
                cur_title = (cur_title == "" ? $i : cur_title " " $i);
            }
            if (ignore_class[cur_class]) next;
            if (cur_class in ignore_class_and_title) {
                req_title = ignore_class_and_title[cur_class];
                if (cur_title ~ req_title) next;
            }
            print $0
        }
    '
}

OPEN_WINS_DATA=$(get_open_wins_data)

echo "$OPEN_WINS_DATA"
