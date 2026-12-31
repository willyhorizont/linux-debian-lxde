#!/bin/bash

SD=$(dirname "$(realpath "$0")")
RD=$(realpath "$SD/..")
V="0.24.26" # ! DON'T FORGET TO CHANGE VERSION BEFORE RUNNING !!!!
T=$(date "+%d %b %Y @ %I:%M %p")
cd "$RD" || exit
esc_v() {
    [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1
    printf '%s' "${1//./\\.}"
}
if ! v_esc=$(esc_v "$V"); then
    echo "[Error] Invalid version format [$V]!" >&2
    exit 1
fi
if [ -f "$RD/changelog.txt" ] && grep -q "version: ${v_esc}" "$RD/changelog.txt"; then
    echo "[Error] Version [$V] already used!" >&2
    exit 1
fi
$HOME/willyhorizont.github.io/linux-debian-lxde/confirm-cmd.sh --msg "Confirm Commit" || exit 1
H="
[Last updated: $T][version: $V]
"
H=$(sed -e '/./,$!d' <<< "$H")
# ! DON'T FORGET TO CHANGE COMMIT MESSAGE BEFORE RUNNING !!!!
M="
[old]

[new]
-- create tiling wm autotiling program --;
add layout-win.sh (auto tiling program) for LXDE|openbox or any EWMH compliant WM;
add win-layout.sh (win layout widget) for LXDE|openbox or any EWMH compliant WM;
update idle.sh, handle layout-win.sh for LXDE|openbox;
update rofi-windows-task-view-mac-mission-control.sh, big updates, sync features across all supported wm;
update ws.sh, fix --empty-ws-mode, fix killing welcome-window;
update LXDE openbox rc xml config, fix --prev --next ws not using --i3-mode, add layout win kb, add and update some win rules, change minimize btn behavior to layout-win.sh --on-minimize-btn</command></action>, change maximize btn behavior to layout-win.sh --on-maximize-btn</command></action>;
update start-desktop.sh, add layout-win.sh to LXDE|openbox;

[working on]
delete dmn-auto-tiling.sh.sh;
delete kb-tile-cur-wrkspc.sh;
update LXDE openbox rc xml config, delete old tile kb;
add gen-fastfetch-config.sh;
update awesome ws, change + to bg black fg yellow, add # on the left;
replace cp-and-replace-user-home.sh to replace-user-home.sh s d | cp;
update desktop manager config, set ask instead of exec .desktop;
prioritize local .desktop;
delete XL theme;
clone breeze theme;
minstall python3-i3ipc;

merge idle-indctr.sh idle-mgr.sh with idle.sh;
minstall more Widget theme;
update awesome rc lua config ws widget, make it overflow scroll;

add swallow;
try xmobar;
try dwm default bar;
try bspwm;
try spectrwm default bar;

try AwesomeWM bar (awful.widget.watch + awful.tooltip + widget:buttons(...));
try Qtile bar (GenPollCommand / GenPollText + qtile-extras TooltipMixin + mouse_callbacks={'Button1': lazy.spawn(...)});

try qtile (EWMH, default panel have my 3 req feature);
try awesomewm (EWMH, default panel have my 3 req feature);
try notionwm, sudo apt install notion;

try LXPanel;

try Eww (ElKowar's Wacky Widgets - X11 & Wayland) (defpoll/deflisten + :tooltip + :onclick);

rename indicator to widget;
add align-csv.sh;
add gen-config.sh;
add windows-control-panel.sh;
add snap-win.sh;
add lock.sh, open idle win on lock kb press in lxde openbox;
add panic.sh, cover screen with windows bsod or windows update;
add lock-mgr.sh;
add mac-control-center.sh;
add fastfetch on click avatar whiskermenu;
try running xpenguins on i3 container;
try running xpenguins on all desktop manager in i3;
tinkering with lightdm, theming, session position;

[TODO #1 i3]
fix i3 openbox logo not showing in lightdm session picker;
try limit tile per ws;

[TODO #1 lxde openbox]
add refresh-desktop.sh to desktop RMB menu;

[TODO #1]
create rofi Windows Notification Area or System Tray / Mac Menu Bar Extras or Status Menus / Linux Status Notifier Area or System Tray;
customize i3 title bar;

create xalendar.py holiday-calendar.py;

try herbstluftwm (EWMH);
try spectrwm (Not EWMH);
try bspwm (Not EWMH, need sxhkd);
try dwm; (Not EWMH, need compile);

--try xmonad--, reason: haskell;
--try leftwm--, reason: no apt install;

try pavucontrol;
add /bin/bash to shell prompt, maybe add distro and session also;
add i3 openbox lxde logo to wallpaper;
search xtrlock alternative;
on idle autolock show Windows Update or Windows BSOD;

[TODO i3 #2]
[TODO i3 #3]
tinkering with i3gaps;

[TODO lxde openbox #2]
[TODO lxde openbox #3]

[TODO #2]
try sxhkd sxhkdrc;
[TODO #3]
backup ~/.profile after another setup;
remove LXfcDE;
remove debian netinst based;
add run-session*.sh to ~/.bashrc;
add tuxcursor;
"
M=$(sed -e '/./,$!d' <<< "$M")
M="$H
$M"
touch "$RD/changelog.txt" && awk -v msg="$M" 'BEGIN {print msg; print ""} {print}' "$RD/changelog.txt" > "$RD/changelog.tmp" && mv "$RD/changelog.tmp" "$RD/changelog.txt"
git add changelog.txt
git add .
git commit -m "$M"
git tag -d "$V" 2>/dev/null
git tag -a "$V" -m "$M"
if [ "$1" == "--force" ]; then
    git push origin main --force
    git push origin --tags --force
    exit 0
fi
git push origin main
git push origin --tags
