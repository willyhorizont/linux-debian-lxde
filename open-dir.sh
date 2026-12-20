#!/bin/bash

SCRIPT_NAME="open-dir.sh"

if [ "$#" -lt 2 ]; then
    echo "Usage: $SCRIPT_NAME <thunar|nemo|pcmanfm|caja> <dir1> [dir2 ...]" >&2
    exit 1
fi

FILE_MGR="$1"
shift

uri_encode() {
    local LC_ALL=C
    local str="$1" out="" c i
    for (( i = 0; i < ${#str}; i++ )); do
        c="${str:i:1}"
        case "$c" in
            [a-zA-Z0-9.~_/-]) out+="$c" ;;
            *) out+=$(printf '%%%02X' "'$c") ;;
        esac
    done
    printf '%s' "$out"
}

NEW_TABS=()
for tgt_dir in "$@"; do
    case "$tgt_dir" in
        file://*)
            tgt_dir="${tgt_dir#file://}"
            tgt_dir=$(printf '%b' "${tgt_dir//%/\\x}")
            ;;
    esac
    case "$tgt_dir" in
        "~")   tgt_dir="$HOME" ;;
        "~/"*) tgt_dir="$HOME/${tgt_dir:2}" ;;
    esac
    abs_dir=$(realpath -m -- "$tgt_dir")
    NEW_TABS+=("file://$(uri_encode "$abs_dir")")
done

if false; then
    true
elif [ "$FILE_MGR" = "thunar" ]; then
    thunar -q 2>/dev/null
    while pgrep -x "thunar" >/dev/null; do
        sleep 0.2
    done
    EXISTING_TABS=$(xfconf-query -c thunar -p /last-tabs-left 2>/dev/null | grep '^file://')
    ALL_TABS=$(printf "%s\n" "$EXISTING_TABS" "${NEW_TABS[@]}" | awk '!seen[$0]++ && NF')
    ARGS=()
    while IFS= read -r uri; do
        [ -n "$uri" ] && ARGS+=(-t string -s "$uri")
    done <<< "$ALL_TABS"
    xfconf-query -c thunar -p /last-restore-tabs -n -t bool -s true 2>/dev/null || \
    xfconf-query -c thunar -p /last-restore-tabs -s true
    xfconf-query -c thunar -p /last-tabs-left -r -R 2>/dev/null
    xfconf-query -c thunar -p /last-tabs-left -n "${ARGS[@]}" --force-array
    setsid -f thunar >/dev/null 2>&1
    awk_filter='$7 == "thunar.Thunar" {print $1}'
elif [ "$FILE_MGR" = "nemo" ]; then
    setsid -f nemo --tabs "${NEW_TABS[@]}" >/dev/null 2>&1
    awk_filter='$7 == "nemo.Nemo" {print $1}'
elif [ "$FILE_MGR" = "pcmanfm" ]; then
    setsid -f pcmanfm "${NEW_TABS[@]}" >/dev/null 2>&1
    awk_filter='$7 == "pcmanfm.Pcmanfm" {print $1}'
elif [ "$FILE_MGR" = "caja" ]; then
    setsid -f caja --tabs "${NEW_TABS[@]}" >/dev/null 2>&1
    awk_filter='$7 == "caja.Caja" {print $1}'
else
    echo "[$SCRIPT_NAME][Error] unsupported file manager [$FILE_MGR]" >&2
    exit 1
fi

while true; do
    wid_fm=$(wmctrl -l -x -G | awk "$awk_filter" 2>/dev/null)
    [ -n "$wid_fm" ] && break
    sleep 0.2
done
