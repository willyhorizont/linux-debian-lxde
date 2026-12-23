#!/bin/bash

SCRIPT_NAME="setup-desktop-manager.sh"

WALLPAPER="$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg"

DESKTOP_MANAGER_FILE="$HOME/willyhorizont.github.io/.config/desktop-manager.sh"
DESKTOP_MANAGER=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$DESKTOP_MANAGER_FILE" 2>/dev/null)
[ -z "$DESKTOP_MANAGER" ] && DESKTOP_MANAGER=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-cmd-line.sh" "$HOME/willyhorizont.github.io/linux-debian-lxde/desktop-manager.sh" 2>/dev/null)
case "$DESKTOP_MANAGER" in
    "nemo-desktop &")
        gsettings set org.nemo.desktop show-desktop-icons true
        exec nemo-desktop
        ;;
    "spacefm --desktop &")
        exec spacefm --desktop
        ;;
    "pcmanfm --desktop &")
        exec pcmanfm --desktop
        ;;
    "xfdesktop &")
        MONITORS=$(xrandr --query 2>/dev/null | awk '/ connected/ {print "monitor"$1}')
        MONITORS="$MONITORS monitor0"
        for mon in $MONITORS; do
            xfconf-query -c xfce4-desktop -p "/backdrop/screen0/${mon}/workspace0/last-image" -n -t string -s "$WALLPAPER" 2>/dev/null || \
            xfconf-query -c xfce4-desktop -p "/backdrop/screen0/${mon}/workspace0/last-image" -s "$WALLPAPER"
            xfconf-query -c xfce4-desktop -p "/backdrop/screen0/${mon}/workspace0/image-style" -n -t int -s 5 2>/dev/null || \
            xfconf-query -c xfce4-desktop -p "/backdrop/screen0/${mon}/workspace0/image-style" -s 5
            xfconf-query -c xfce4-desktop -p "/backdrop/screen0/${mon}/workspace0/color-style" -n -t int -s 0 2>/dev/null || \
            xfconf-query -c xfce4-desktop -p "/backdrop/screen0/${mon}/workspace0/color-style" -s 0
        done
        exec xfdesktop
        ;;
    "caja --force-desktop --no-default-window &")
        gsettings set org.mate.background show-desktop-icons true
        exec caja --force-desktop --no-default-window
        ;;
    *)
        gsettings set org.nemo.desktop show-desktop-icons true
        exec nemo-desktop
        ;;
esac
