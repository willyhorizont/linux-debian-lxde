#!/bin/bash

SD=$(dirname "$(realpath "$0")")
RD=$(realpath "$SD/..")
V="0.20.8" # ! DON'T FORGET TO CHANGE VERSION BEFORE RUNNING !!!!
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
sync with text-editor.csv;
update .bashrc, remove minstall purgex flatinst flatuninst termul;
add minstall.sh, also improve and some fix and optimization;
add purgex.sh, also improve and some fix and optimization;
add flatinst.sh, also improve and some fix and optimization;
add flatuninst.sh, also improve and some fix and optimization;
add termul.sh;
-- install flameshot --;
-- fix screenshot, maybe try flameshot scrot i3-scrot --;
add screenshot.sh;
big update in install.sh, replace clean_install with minstall.sh, replace clean_purge with purgex.sh, remove scrot install, add Setup Flatpak, add flatinst LS_FLATPKG, add more neovim fix;
update create-desktop-shortcuts.sh, cleanup flatpak pkgs, with text-editor.csv, add Screenshot Tool, add Screenrecorder;
update awesome rc lua config, add screenshot kb;
update i3 config, add screenshot kb;
update lxde openbox rc xml config, add screenshot kb, format some xml block to oneline;

[working on]
rename dmn-screensavr.sh to idle.sh;
update awesome rc lua config, add idle.sh;
minstall more Widget theme;
update xfce4-panel systray css height;
update awesome rc lua config, make floating win can not be minimized;
update awesome rc lua config, add dialog win rule to float;
update awesome rc lua config ws widget, make it overflow scroll;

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
