#!/bin/bash

WALLPAPER="$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg"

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
