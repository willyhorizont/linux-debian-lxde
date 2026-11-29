#!/bin/bash

$HOME/willyhorizont.github.io/linux/confirm-cmd.sh --msg "Confirm Commit" || exit 1

SD=$(dirname "$(realpath "$0")")
RD=$(realpath "$SD/..")
V="0.12.1" # ! DON'T FORGET TO CHANGE VERSION BEFORE RUNNING !!!!
T=$(date "+%d %b %Y @ %I:%M %p")
cd "$RD" || exit

H="
[Last updated: $T][version: $V]
"
H=$(sed -e '/./,$!d' <<< "$H")
# ! DON'T FORGET TO CHANGE COMMIT MESSAGE BEFORE RUNNING !!!!
M="
[new]
-- try xfdesktop4 --;
-- add tilix window rule --;
-- add kitty window rule --;
-- add tilda window rule --;
-- add l3afpad window rule --;
-- add caja config --;
-- fix xfce4-panel --quit and --restart if still buggy --;
add rofi to .windowignore;
fix xfce4-panel genmon stuck on startup;
update lxde openbox, replace caja --force-desktop with xfdesktop;
update i3, replace caja --no-desktop with xfdesktop;
update .windowignore, replace desktop_window.Caja with xfdesktop.Xfdesktop, add rofi.Rofi;
add i3 .windowignore, copy of .windowignore but without xfdesktop.Xfdesktop Desktop, add rofi.Rofi;
update create-desktop-shortcuts.sh, add org.gnome.Terminal.desktop caja-browser.desktop, add rofi-manage-apps.sh --clear cache;
move get-open-wrkspc.sh here;
update get-open-wrkspc.sh kb-tile-cur-wrkspc.sh path to this repo;
update install.sh, make start-desktop.sh --kill run sync, make rofi-manage-apps.sh --clear-cache run sync, fix copy xfce4 config, add i3 .windowignore; make style-selector.sh --default run sync;
move kb-tile-cur-wrkspc.sh here;
update README.md, add mousepad pluma to Text Editor install command, add xfce4-terminal gnome-terminal tilix tilda alacritty kitty to Terminal Emulator install command, replace caja with xfdesktop4 in Desktop install command, add thunar caja to File Manager install command, add Setup Mate, add Setup Plank;
update run-session.sh, update thunar launch script append new tabs with existing tabs;
delete lxde openbox setup-desktop.sh;
add setup-desktop.sh, setup xfdesktop;
update unshow-desktop.sh, replace desktop_window.Caja with xfdesktop.Xfdesktop;
update wrkspc-indctr.sh, replace caja.Caja with xfdesktop.Xfdesktop, replace caja --no-desktop with xfdesktop, add close_unwanted_wins;
update gtk-3.0 gtk.css, remove caja css rule;
update thunar.xml config, set misc-open-new-window-as-tab to false, remove hardcoded last-tabs;
add xfce4-desktop.xml config;
delete caja.ini;
add mate.ini;
add plank.ini;
delete old plank.ini;
update i3 config, replace caja --no-desktop with xfdesktop, add Xfdesktop window rule, add Tilda window rule, remove blu-lght-fltr.sh hsetroot setup-desktop.sh;
update and fix start-desktop.sh, replace dash with bash, add close_unwanted_wins, fix killing using new kill-until-die.sh, add xfdesktop --quit for i3, add blu-lght-fltr.sh hsetroot setup-desktop.sh, wait whiskermenu, wait docklike, wait all genmon, wait systray;
update and fix lxde autostart, remove --daemon from picom, fix hsetroot, replace caja --force-desktop with xfdesktop, fix blu-lght-fltr.sh, fix start-desktop.sh, remove blu-lght-fltr.sh hsetroot setup-desktop.sh;
update and fix openbox autostart, remove --daemon from picom, replace caja --force-desktop with xfdesktop, remove blu-lght-fltr.sh hsetroot setup-desktop.sh;
replace echo error with append-log-msg.sh;
purge l3afpad;

[working on]
purge pcmanfm;
purge lxterminal;
rename rofi-manage-apps.sh to rofi-apps-provider.sh
create mousepad config;
create pluma config;
create tilix config;
create kitty config;
create tilda config;
create snap-win.sh;
add text editor to fav apps;
add fastfetch on click avatar whiskermenu;
change caja .desktop icon;
create lock.sh, open idle win on lock kb press in lxde openbox;
create panic.sh, cover screen with windows bsod or windows update;
create control-center.sh;
create lock-mgr.sh;
create windows-control-panel.sh;
try running xpenguins on i3 container;
try running xpenguins on caja;
tinkering with lightdm, theming, session position;
create base i3 start-desktop.sh;
create base i3 config;
create base lxde openbox rc xml config;
create base lxde openbox start-desktop.sh;
create base lxde openbox autostart;
rename styles windows-7-or-10-style to tint2;
rename i3 styles windows-7-or-10-style to tint2;
add styles xfce4-panel;
add i3 styles xfce4-panel;
update wrkspc-indctr.sh, add --mode xfce4-panel <txt></txt>\n<txtclick></txtclick>\n<tool></tool>;
create tiling wm autotiling program;

[TODO #1 i3]
fix i3 openbox logo not showing in lightdm session picker;
try limit tile per ws;

[TODO #1 lxde openbox]
add refresh-desktop.sh to desktop RMB menu;

[TODO #1]
create rofi Windows Notification Area or System Tray / Mac Menu Bar Extras or Status Menus / Linux Status Notifier Area or System Tray;
customize i3 title bar;
add icon to rofi-fav-apps.sh;
create xalendar.py holiday-calendar.py;
try qtile (EWMH, default panel have my 3 req feature);
try awesomewm (EWMH, default panel have my 3 req feature);
try notionwm, sudo apt install notion;
try herbstluftwm (EWMH);
try spectrwm (Not EWMH);
try bspwm (Not EWMH, need sxhkd);
try dwm; (Not EWMH, need compile);
--try xmonad--, reason: haskell;
--try leftwm--, reason: no apt install;
--try Eww (ElKowar's Wacky Widgets - X11 & Wayland) (defpoll/deflisten + :tooltip + :onclick)--, reason no apt install;
try dzen2;
--try MATE Panel (mate-panel + Command Applet mate-applets)--, reason too much bloat;
try LXPanel;
try XFCE4 Panel (xfce4-genmon-plugin <txt> + <tool>content</tool> sed 's/&/&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' + <txtclick>cmd_click</txtclick> (or <click> for icon));
try AwesomeWM (awful.widget.watch + awful.tooltip + widget:buttons(...));
try Qtile (GenPollText / GenPollCommand + qtile-extras TooltipMixin + mouse_callbacks={'Button1': lazy.spawn(...)});
install flatpak;
install flameshot;
install obs via flatpak;
try pavucontrol;
fix screenshot, maybe try flameshot scrot i3-scrot;
add screen recorder, maybe obs screen recorder via flatpak;
add /bin/bash to shell prompt, maybe add distro and session also;
add i3 openbox lxde logo to wallpaper;
search xtrlock alternative;
on idle autolock show Windows Update or Windows BSOD;

[TODO i3 #2]
[TODO i3 #3]
tinkering with i3gaps;

[TODO lxde openbox #2]
[TODO lxde openbox #3]
make lxde openbox, make all windows always on top, make all windows can not be minimized, make all windows can not be resized, make it extremely auto tiling;

[TODO #2]
make window font size smaller;
try more bottom panel combo;
try panels again to see features;
find panel that have can communicate via some signal;
find panel that have can communicate via some signal, maybe try dwmblocks xsetroot dwmblocks-async i3blocks;
try vertical panel only for open wins in cur ws;
try create vertical panel only for open winds in cur ws using ElKowar's Wacky Widgets;
try tint2 taskbar_mode multi_desktop pager;
try sxhkd sxhkdrc;
[TODO #3]
backup ~/.profile after another setup;
remove LXfcDE;
remove debian netinst based;
add run-session*.sh to ~/.bashrc;
move everything to single install.sh script;
merge willyhorizont.github.io/linux-debian-lxde to willyhorizont.github.io/linux;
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
