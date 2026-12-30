#!/bin/bash

CALLER_NAME="unknown"
USE_NOTIFY=false
DEPS=()

while [ "$#" -gt 0 ]; do
    case "$1" in
        --name)
            if [ -n "$2" ]; then
                CALLER_NAME="$2"
                shift 2
            else
                echo "Error: Missing value for --name!"
                exit 1
            fi
            ;;
        --notify)
            USE_NOTIFY=true
            shift
            ;;
        *)
            DEPS+=("$1")
            shift
            ;;
    esac
done

[ "${#DEPS[@]}" -eq 0 ] && exit 0

declare -A PKG_MAP=(
    ["xprop"]="x11-utils"
    ["xwininfo"]="x11-utils"
    ["xdpyinfo"]="x11-utils"
    ["xset"]="x11-xserver-utils"
    ["xrdb"]="x11-xserver-utils"
    ["xrandr"]="x11-xserver-utils"
    ["pactl"]="pulseaudio-utils"
    ["nmcli"]="network-manager"
    ["bluetoothctl"]="bluez"
    ["notify-send"]="libnotify-bin"
    ["inotifywait"]="inotify-tools"
    ["pkill"]="procps"
    ["pgrep"]="procps"
    ["awk"]="mawk"
    ["python3"]="python3"
)

MISSING_PKGS=()
declare -A SEEN_PKGS=()

for cmd in "${DEPS[@]}"; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        pkg="${PKG_MAP[$cmd]:-$cmd}"
        if [ -z "${SEEN_PKGS[$pkg]}" ]; then
            SEEN_PKGS[$pkg]=1
            MISSING_PKGS+=("$pkg")
        fi
    fi
done

if [ "${#MISSING_PKGS[@]}" -gt 0 ]; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$CALLER_NAME] Error: missing dependencies [${MISSING_PKGS[*]}]"
    if [ "$USE_NOTIFY" = true ] && command -v notify-send >/dev/null 2>&1; then
        notify-send "[$CALLER_NAME]" "Error: missing dependencies [${MISSING_PKGS[*]}]"
    fi
    exit 1
fi

exit 0
