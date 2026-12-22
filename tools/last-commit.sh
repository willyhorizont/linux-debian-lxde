#!/bin/bash

$HOME/willyhorizont.github.io/linux-debian-lxde/confirm-cmd.sh --msg "Confirm Commit" || exit 1

SD=$(dirname "$(realpath "$0")")
RD=$(realpath "$SD/..")
V="0.18.15" # ! DON'T FORGET TO CHANGE VERSION BEFORE RUNNING !!!!
T=$(date "+%d %b %Y @ %I:%M %p")
cd "$RD" || exit

H="
[Last updated: $T][version: $V]
"
H=$(sed -e '/./,$!d' <<< "$H")
# ! DON'T FORGET TO CHANGE COMMIT MESSAGE BEFORE RUNNING !!!!
M="
[old]

[new]
add awesome set-num-ws.lua;
remove DESKTOP_SESSION req;
support awesome;
update rofi-windows-task-view-mac-mission-control.sh, remove DESKTOP_SESSION req, fix --plus, fix --mov-win, support awesome, use awesome set-num-ws.lua, update --goto-ws --mov-cur-win --mov-cur-ws, make --number require one of --goto-ws --mov-cur-win --mov-cur-ws;
update lxsession-logout.sh, remove DESKTOP_SESSION req;
update rofi-powr-mnu.sh, remove DESKTOP_SESSION req, notify unsupported action instead;
update run-session.sh, remove DESKTOP_SESSION req, support awesome, use awesome set-num-ws.lua;
update start-desktop.sh, remove DESKTOP_SESSION req;
update ws.sh, remove DESKTOP_SESSION req, support awesome, use awesome set-num-ws.lua;
update awesome rc lua config, add alttab kb, add go to ws kb, add mov focused win to ws kb, add vol-up vol-down mute-mic mute-vol brightness-up brightness-down lock kb, use rofi-windows-task-view-mac-mission-control.sh --goto-ws --mov-cur-win --mov-cur-ws, add more kb;
update i3 config, add --mov-cur-ws --number x;
update lxde openbox rc xml config, add --mov-cur-ws --number x;

[working on]
update rofi-powr-mnu.sh, add awesome cmd logout;
update i3 config, add show KB, add move focused win to other ws kb, add move focused ws to other ws kb;
update lxde openbox rc xml config, add show KB, add move focused win to other ws kb, add move focused ws to other ws kb;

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
create tiling wm autotiling program;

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

install flameshot;
try pavucontrol;
fix screenshot, maybe try flameshot scrot i3-scrot;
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
git push origin main
git push origin --tags
