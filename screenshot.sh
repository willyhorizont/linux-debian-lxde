#!/bin/bash

SCRIPT_NAME="screenshot.sh"
AREA_MODE=false
MENU_MODE=true
DELAY_MODE=false
DELAY_IN_SEC=0
SELECTED_TOOL=""
ROFI_USED=false

show_help() {
    echo "Format: $SCRIPT_NAME [-f|--full] [-a|--area] [-d|--delay [seconds]]"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -f|--full)
            MENU_MODE=false
            AREA_MODE=false
            shift
            ;;
        -a|--area)
            MENU_MODE=false
            AREA_MODE=true
            shift
            ;;
        -d|--delay)
            DELAY_MODE=true
            if [[ -n "$2" && "$2" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
                DELAY_IN_SEC="$2"
                shift 2
            else
                DELAY_IN_SEC=""
                shift
            fi
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "Error: Unknown option '$1'"
            show_help
            exit 1
            ;;
    esac
done

has_cmd() {
    command -v "$1" >/dev/null 2>&1
}

has_flatpak() {
    has_cmd flatpak && flatpak info "$1" >/dev/null 2>&1
}

ALL_TOOLS=(
    "Flameshot"
    "ksnip"
    # "Spectacle (KDE)"
    "maim"
    "FFmpeg (x11grab)"
    "Xfce Screenshooter"
    "Shutter"
    "GNOME Screenshot"
    "MATE Screenshot"
    "ImageMagick import"
    "xwd"
    "xsnap"
    "scrot"
    # "ScreenGrab (LXQt)"
    "Kazam"
    "VokoscreenNG"
)

is_tool_installed() {
    case "$1" in
        "Flameshot")            has_flatpak org.flameshot.Flameshot ;;
        "ksnip")                has_flatpak org.ksnip.ksnip ;;
        # "Spectacle (KDE)")      has_flatpak org.kde.spectacle ;;
        "maim")                 has_cmd maim ;;
        "FFmpeg (x11grab)")     has_cmd ffmpeg && has_cmd xdpyinfo && has_cmd awk ;;
        "Xfce Screenshooter")   has_cmd xfce4-screenshooter ;;
        "Shutter")              has_cmd shutter ;;
        "GNOME Screenshot")     has_cmd gnome-screenshot ;;
        "MATE Screenshot")      has_cmd mate-screenshot ;;
        "ImageMagick import")   has_cmd import ;;
        "xwd")                  has_cmd xwd && has_cmd convert ;;
        "xsnap")                has_cmd xsnap && has_cmd convert ;;
        "scrot")                has_cmd scrot ;;
        # "ScreenGrab (LXQt)")    has_cmd screengrab ;;
        "Kazam")                has_cmd kazam ;;
        "VokoscreenNG")         has_cmd vokoscreen-ng ;;
        *)                      return 1 ;;
    esac
}

get_default_tool() {
    for t in "${ALL_TOOLS[@]}"; do
        if is_tool_installed "$t"; then
            echo "$t"
            return 0
        fi
    done
    return 1
}

prompt_delay() {
    if ! has_cmd rofi; then
        DELAY_IN_SEC=0
        return 0
    fi
    ROFI_USED=true
    local input
    input=$(rofi -dmenu -p "Set Delay in Secs" -theme-str 'window { width: 10%; } listview {enabled: false;} entry {placeholder: "0";}')
    local exit_code=$?
    if [ $exit_code -ne 0 ]; then
        exit 0
    fi
    if [[ -z "$input" ]]; then
        DELAY_IN_SEC=0
    elif [[ "$input" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
        DELAY_IN_SEC="$input"
    else
        has_cmd notify-send && notify-send "[$SCRIPT_NAME]" "Invalid delay '$input', using 0s" >/dev/null 2>&1
        DELAY_IN_SEC=0
    fi
}

select_tool_menu() {
    ROFI_USED=true
    while true; do
        local menu_lines=""
        local status_label
        for t in "${ALL_TOOLS[@]}"; do
            if is_tool_installed "$t"; then
                status_label="installed"
            else
                status_label="not installed"
            fi
            menu_lines+="${t} [${status_label}]"$'\n'
        done
        local chosen
        chosen=$(printf '%s' "$menu_lines" | rofi -dmenu -i -p "Screenshot with")
        local exit_code=$?
        if [ $exit_code -ne 0 ] || [ -z "$chosen" ]; then
            return 1
        fi
        local tool_name="${chosen% \[installed\]}"
        tool_name="${tool_name% \[not installed\]}"
        if is_tool_installed "$tool_name"; then
            SELECTED_TOOL="$tool_name"
            return 0
        else
            has_cmd notify-send && notify-send "[$tool_name Screenshot Tool]" "not installed" >/dev/null 2>&1
        fi
    done
}

if $MENU_MODE; then
    if ! has_cmd rofi; then
        echo "Error: rofi is not installed." >&2
        exit 1
    fi
    ROFI_USED=true
    SELECTED_TOOL=$(get_default_tool)
    while true; do
        CURRENT_LABEL="${SELECTED_TOOL:-None}"
        CHOICE=$(printf "Screenshot with [%s]\nScreenshot Entire Screen\nScreenshot Area\n" "$CURRENT_LABEL" | rofi -dmenu -i -p "Screenshot")
        EXIT_CODE=$?
        if [ $EXIT_CODE -ne 0 ] || [ -z "$CHOICE" ]; then
            exit 0
        fi
        case "$CHOICE" in
            "Screenshot with ["*)
                select_tool_menu
                ;;
            "Screenshot Entire Screen")
                AREA_MODE=false
                prompt_delay
                break
                ;;
            "Screenshot Area")
                AREA_MODE=true
                prompt_delay
                break
                ;;
        esac
    done
elif $DELAY_MODE && [ -z "$DELAY_IN_SEC" ]; then
    prompt_delay
fi

if [[ -z "$SELECTED_TOOL" ]]; then
    SELECTED_TOOL=$(get_default_tool)
fi

if [[ -z "$SELECTED_TOOL" ]]; then
    echo "Error: No supported screenshot tool found." >&2
    exit 1
fi

if [[ "$DELAY_IN_SEC" != "0" ]]; then
    sleep "$DELAY_IN_SEC"
elif $ROFI_USED; then
    sleep 0.2
fi

mkdir -p "$HOME/Pictures/Screenshots/"
NEW_SCREENSHOT_FILE_PATH="$HOME/Pictures/Screenshots/screenshot-$(date +%Y-%m-%d-%s).jpg"

send_notif() {
    local tool_name="$1"
    if has_cmd notify-send; then
        if [ -f "$NEW_SCREENSHOT_FILE_PATH" ]; then
            notify-send "[$tool_name Screenshot Tool]" "$NEW_SCREENSHOT_FILE_PATH created" >/dev/null 2>&1
        fi
    fi
}

if $AREA_MODE; then
    ## Screenshot Area
    case "$SELECTED_TOOL" in
        "Flameshot")            flatpak run --filesystem=host org.flameshot.Flameshot gui -p "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "Flameshot" ;;
        "ksnip")                flatpak run --filesystem=host org.ksnip.ksnip -r -s -p "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "ksnip" ;;
        # "Spectacle (KDE)")      flatpak run --filesystem=host org.kde.spectacle -r -b -n -p -o "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "Spectacle (KDE)" ;;
        "maim")                 maim -s -m 10 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "maim" ;;
        "FFmpeg (x11grab)")     ffmpeg -loglevel error -f x11grab -draw_mouse 1 -select_region 1 -show_region 1 -i "$DISPLAY" -vframes 1 -q:v 1 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "FFmpeg (x11grab)" ;;
        "Xfce Screenshooter")   xfce4-screenshooter -r -m --save "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "Xfce Screenshooter" ;;
        "Shutter")              shutter -s -e -n -o "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "Shutter" ;;
        "GNOME Screenshot")     gnome-screenshot -a -p -b -f "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "GNOME Screenshot" ;;
        "MATE Screenshot")      mate-screenshot -a -p -b -f "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "MATE Screenshot" ;;
        "ImageMagick import")   import -quality 100 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "ImageMagick import" ;;
        "xwd")                  xwd -silent 2>/dev/null | convert xwd:- -quality 100 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "xwd" ;;
        "xsnap")                xsnap -file - 2>/dev/null | convert xpm:- -quality 100 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "xsnap" ;;
        "scrot")                scrot -s -p -q 100 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "scrot" ;;
        # "ScreenGrab (LXQt)")    screengrab -r >/dev/null 2>&1 && send_notif "ScreenGrab (LXQt)" ;;
        "Kazam")                kazam -a >/dev/null 2>&1 && send_notif "Kazam" ;;
        "VokoscreenNG")         vokoscreen-ng >/dev/null 2>&1 && send_notif "VokoscreenNG" ;;
    esac
else
    ## Screenshot Entire Screen
    case "$SELECTED_TOOL" in
        "Flameshot")            flatpak run --filesystem=host org.flameshot.Flameshot full -p "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "Flameshot" ;;
        "ksnip")                flatpak run --filesystem=host org.ksnip.ksnip -f -s -p "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "ksnip" ;;
        # "Spectacle (KDE)")      flatpak run --filesystem=host org.kde.spectacle -f -b -n -p -o "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "Spectacle (KDE)" ;;
        "maim")                 maim -m 10 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "maim" ;;
        "FFmpeg (x11grab)")     ffmpeg -loglevel error -f x11grab -draw_mouse 1 -video_size "$(xdpyinfo | awk '/dimensions/{print $2}')" -i "$DISPLAY" -vframes 1 -q:v 1 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "FFmpeg (x11grab)" ;;
        "Xfce Screenshooter")   xfce4-screenshooter -f -m --save "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "Xfce Screenshooter" ;;
        "Shutter")              shutter -f -e -n -o "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "Shutter" ;;
        "GNOME Screenshot")     gnome-screenshot -p -b -f "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "GNOME Screenshot" ;;
        "MATE Screenshot")      mate-screenshot -p -b -f "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "MATE Screenshot" ;;
        "ImageMagick import")   import -window root -quality 100 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "ImageMagick import" ;;
        "xwd")                  xwd -root -silent 2>/dev/null | convert xwd:- -quality 100 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "xwd" ;;
        "xsnap")                xsnap -nograb -file - 2>/dev/null | convert xpm:- -quality 100 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "xsnap" ;;
        "scrot")                scrot -p -q 100 "$NEW_SCREENSHOT_FILE_PATH" >/dev/null 2>&1 && send_notif "scrot" ;;
        # "ScreenGrab (LXQt)")    screengrab -f >/dev/null 2>&1 && send_notif "ScreenGrab (LXQt)" ;;
        "Kazam")                kazam -f >/dev/null 2>&1 && send_notif "Kazam" ;;
        "VokoscreenNG")         vokoscreen-ng >/dev/null 2>&1 && send_notif "VokoscreenNG" ;;
    esac
fi
