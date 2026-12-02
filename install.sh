#!/bin/bash

log() {
    local C_BLUE="\e[1;38;2;0;173;216m"
    local C_GREEN="\e[1;38;2;204;255;0m"
    local C_RED="\e[1;38;2;255;20;147m"
    local C_RESET="\e[0m"
    printf "${C_BLUE}[${C_RED}install.sh${C_BLUE}]@[${C_GREEN}%s${C_BLUE}]@[${C_RED}%s${C_BLUE}]${C_RESET}\n" "$(LC_TIME=C date '+%a-%d-%b-%Y|%I:%M:%S%p')" "$*"
}

clean_install() {
    local ls_pkg
    ls_pkg=$(awk '{sub(/#.*/, ""); if (NF > 0) print $1}')
    if [ -n "$ls_pkg" ]; then
        sudo apt install --no-install-recommends -y $ls_pkg
    fi
}

clean_purge() {
    local ls_pkg
    ls_pkg=$(awk '{sub(/#.*/, ""); if (NF > 0) print $1}')
    if [ -n "$ls_pkg" ]; then
        sudo apt purge -y $ls_pkg && sudo apt autoremove -y --purge
    fi
}

protect_core_pkgs() {
    log "Protect Core Desktop Packages"
    clean_install << 'EOF'
xorg
xserver-xorg
openbox
obconf
lightdm
lightdm-gtk-greeter
lxpolkit
openbox-lxde-session
lxde-common
lxde-settings-daemon
lxsession
lxsession-logout
lxrandr
lxappearance
lxappearance-obconf
lxinput
lxmenu-data
libmenu-cache-bin
EOF
}

log "Start"

sudo apt update

log "Setup Closest Fastest Mirror"
clean_install << 'EOF'
netselect-apt
EOF

TMP_SOURCES=$(mktemp)
sudo netselect-apt -n -a "$(dpkg --print-architecture)" trixie -o "$TMP_SOURCES"

CLOSEST_FASTEST_MIRROR=$(awk '/^deb / {print $2; exit}' "$TMP_SOURCES")
rm -f "$TMP_SOURCES"

if [ -n "$CLOSEST_FASTEST_MIRROR" ]; then
    log "Closest Fastest Mirror found: $CLOSEST_FASTEST_MIRROR"
    if [ -f "/etc/apt/sources.list.d/debian.sources" ]; then
        sudo cp -n /etc/apt/sources.list.d/debian.sources /etc/apt/sources.list.d/debian.sources.bak
        sudo sed -i -E "s|^URIs: https?://[^/]+/debian/?|URIs: $CLOSEST_FASTEST_MIRROR|" /etc/apt/sources.list.d/debian.sources
    elif [ -f "/etc/apt/sources.list" ]; then
        sudo cp -n /etc/apt/sources.list /etc/apt/sources.list.bak
        sudo sed -i -E "s|https?://[^/]+/debian/?|$CLOSEST_FASTEST_MIRROR|g" /etc/apt/sources.list
    fi
fi

log "System Upgrade"
sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y --purge

log "Install Config editor"
clean_install << 'EOF'
dconf-cli
libglib2.0-bin
dconf-gsettings-backend
gsettings-desktop-schemas
EOF

log "Install Utility Tools"
clean_install << 'EOF'
wmctrl
xdotool
x11-utils # xprop
bc
jq
# xcape
EOF

log "Install Text Editor"
clean_install << 'EOF'
nano
micro
pluma
gedit
geany
mousepad
gnome-text-editor
EOF

log "Install Terminal Emulator"
clean_install << 'EOF'
fzf
xfce4-terminal
gnome-terminal
tilix
alacritty
kitty
tilda
EOF

log "Install Version Control"
clean_install << 'EOF'
git
gh
lazygit
git-delta
EOF

log "Install Font"
clean_install << 'EOF'
fonts-jetbrains-mono
EOF

log "Install Brightness control"
clean_install << 'EOF'
brightnessctl
EOF

log "Install Cron"
clean_install << 'EOF'
cron
EOF

log "Install Blue Light Filter"
clean_install << 'EOF'
xsct
EOF

log "Install Audio Tools"
clean_install << 'EOF'
pipewire-audio
pipewire-pulse
pulseaudio-utils
EOF

log "Install Bluetooth Tools"
clean_install << 'EOF'
bluez
bluez-tools
EOF

log "Install Desktop"
clean_install << 'EOF'
hsetroot
xfdesktop4
EOF

log "Install File Manager"
clean_install << 'EOF'
thunar
caja
EOF

log "Install Web Browser"
clean_install << 'EOF'
firefox-esr
chromium
epiphany-browser
EOF

log "Install Task Manager / Activity Monitor"
clean_install << 'EOF'
lxtask
btop
EOF

log "Install Calendar"
clean_install << 'EOF'
calcurse
EOF

log "Install Calculator"
clean_install << 'EOF'
galculator
EOF

log "Install Panel or Bar"
clean_install << 'EOF'
plank
tint2
xfce4-panel
xfce4-whiskermenu-plugin
xfce4-docklike-plugin
xfce4-genmon-plugin
EOF

log "Install Compositor"
clean_install << 'EOF'
picom
# xcompmgr
EOF

log "Install App Launcher"
clean_install << 'EOF'
rofi
EOF

log "Install App Power Tools"
clean_install << 'EOF'
power-profiles-daemon
acpi
EOF

log "Install Notification Tools"
clean_install << 'EOF'
dunst
libnotify-bin
inotify-tools
EOF

log "Install Cursor Theme"
clean_install << 'EOF'
dmz-cursor-theme
breeze-cursor-theme
EOF

log "Install Icon Theme"
clean_install << 'EOF'
hicolor-icon-theme
breeze-icon-theme
adwaita-icon-theme
papirus-icon-theme
EOF

log "Install Locker"
clean_install << 'EOF'
xprintidle
xtrlock
xss-lock
EOF

log "Install Video Player"
clean_install << 'EOF'
mpv
EOF

log "Install Audio Player"
clean_install << 'EOF'
lxmusic
EOF

log "Install Image Viewer"
clean_install << 'EOF'
gpicview
EOF

log "Install Torrent Download Manager"
clean_install << 'EOF'
transmission-gtk
EOF

log "Install Screenshot Tools"
clean_install << 'EOF'
scrot
EOF

log "Install Clipboard Manager"
clean_install << 'EOF'
xclip
EOF

log "Install i3 Tiling Window Manager"
clean_install << 'EOF'
i3-wm
# autotiling
EOF

log "Enable Reverse Scroll and Turn On Touchpad Tapping"
sudo mkdir -p /etc/X11/xorg.conf.d/ && cat << 'EOF' | sudo tee /etc/X11/xorg.conf.d/30-touchpad.conf > /dev/null
Section "InputClass"
    Identifier "touchpad catchall"
    MatchIsTouchpad "on"
    MatchDevicePath "/dev/input/event*"
    Driver "libinput"
    Option "NaturalScrolling" "true"
    Option "Tapping" "on"
EndSection
EOF

log "Disable Screen Blank"
sudo mkdir -p /etc/X11/xorg.conf.d/ && sudo tee /etc/X11/xorg.conf.d/10-monitor.conf > /dev/null << 'EOF'
Section "Monitor"
    Identifier "Monitor0"
    Option "DPMS" "false"
EndSection
Section "ServerFlags"
    Option "BlankTime" "0"
    Option "StandbyTime" "0"
    Option "SuspendTime" "0"
    Option "OffTime" "0"
    Option "NoPM" "true"
EndSection
EOF

log "Disable Mouse Acceleration"
sudo tee /etc/X11/xorg.conf.d/50-mouse-acceleration.conf > /dev/null << 'EOF'
Section "InputClass"
    Identifier "My Pointer Acceleration Override"
    MatchIsPointer "yes"
    Driver "libinput"
    Option "AccelProfile" "flat"
EndSection
EOF

log "Disable Camera Startup"
echo "blacklist uvcvideo" | sudo tee /etc/modprobe.d/block-camera.conf > /dev/null

log "Setup Shell Prompt"
python3 "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-shell-prompt.py" # ~/.bashrc
sudo python3 "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-shell-prompt.py" # /root/.bashrc
source "$HOME/.bashrc"

log "Disable Printer Daemon"
sudo systemctl disable --now cups-browsed.service cups.service cups.path cups.socket 2>/dev/null || true

log "Disable Modem Daemon"
sudo systemctl disable --now ModemManager.service 2>/dev/null || true

log "Disable Docker Daemon"
sudo systemctl disable --now docker.service containerd.service 2>/dev/null || true
sudo systemctl enable --now docker.socket 2>/dev/null || true

log "Enable Audio Tools Daemon"
systemctl --user daemon-reload
systemctl --user --now disable pulseaudio.service pulseaudio.socket 2>/dev/null || true
systemctl --user --now enable pipewire pipewire-pulse wireplumber

log "Enable Cron Daemon"
sudo systemctl enable --now cron

log "Setup Blue Light Filter"
{
    crontab -l 2>/dev/null | grep -v "blu-lght-fltr.sh" || true
    cat << 'EOF'
*/5 * * * * DISPLAY=:0 XAUTHORITY=$HOME/.Xauthority "$HOME/willyhorizont.github.io/linux/blu-lght-fltr.sh" >/dev/null 2>&1
EOF
} | crontab -

log "Setup Locker"
clean_purge << 'EOF'
lxlock
EOF
sudo ln -sf /usr/bin/xtrlock /usr/bin/lxlock

log "Setup Display Manager"
sudo mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d/
sudo tee /etc/lightdm/lightdm-gtk-greeter.conf.d/99-custom.conf > /dev/null << 'EOF'
[greeter]
hide-user-image=true
indicators=~host;~spacer;~clock;~spacer;~session;~power
clock-format=%a, %d %b %Y | %I:%M:%S %p
EOF

log "Purge GUI User Management Tools"
clean_install << 'EOF'
libuser1
EOF
clean_purge << 'EOF'
usermode
EOF

log "Purge Network Manager Applet"
clean_install << 'EOF'
network-manager
libmm-glib0
libndp0
libnm0
libteamdctl0
dns-root-data
dnsmasq-base
libnma-common
libnma0
EOF
clean_purge << 'EOF'
network-manager-applet
EOF

log "Purge Dictionary stuff"
clean_purge << 'EOF'
goldendict-ng
kasumi
EOF

log "Purge Unused Video Player"
clean_purge << 'EOF'
mplayer
EOF

log "Purge Power Indicator Applet"
clean_purge << 'EOF'
fdpowermon
EOF

log "Purge Scanner Tools"
clean_purge << 'EOF'
xsane
sane-utils
EOF

log "Purge Printer Stuff"
clean_purge << 'EOF'
system-config-printer
system-config-printer-common
EOF

log "Purge GUI Package Manager"
clean_purge << 'EOF'
synaptic
EOF

log "Purge Unused Torrent Download Manager"
clean_purge << 'EOF'
deluge
deluge-common
deluge-gtk
EOF

log "Purge Unused Screenshot Tools"
clean_purge << 'EOF'
gnome-screenshot
EOF

log "Purge Unused Locker"
clean_purge << 'EOF'
light-locker
xscreensaver
gnome-screensaver
slock
xlock
i3lock
slimlock
xsecurelock
suckless-tools
EOF

log "Purge Qt"
clean_purge << 'EOF'
fcitx-frontend-qt5
fcitx-frontend-qt6
fcitx5-config-qt
fcitx5-frontend-qt5
fcitx5-frontend-qt6
libfcitx-qt5-1
libfcitx-qt5-data
libfcitx5-qt-data
libfcitx5-qt1
libfcitx5-qt6-1
libkf6dbusaddons-bin
libkf6dbusaddons-data
libkf6dbusaddons6
libkf6itemviews-data
libkf6itemviews6
libkf6widgetsaddons-data
libkf6widgetsaddons6
libqt5core5t64
libqt5dbus5t64
libqt5gui5t64
libqt5network5t64
libqt5positioning5
libqt5printsupport5t64
libqt5qml5
libqt5qmlmodels5
libqt5quick5
libqt5quickwidgets5
libqt5svg5
libqt5waylandclient5
libqt5waylandcompositor5
libqt5webchannel5
libqt5webengine-data
libqt5webenginecore5
libqt5webenginewidgets5
libqt5widgets5t64
libqt5x11extras5
libqt6core6t64
libqt6dbus6
libqt6gui6
libqt6network6
libqt6opengl6
libqt6qml6
libqt6qmlmeta6
libqt6qmlmodels6
libqt6qmlworkerscript6
libqt6quick6
libqt6svg6
libqt6waylandclient6
libqt6waylandcompositor6
libqt6widgets6
libqt6wlshellintegration6
qt5-gtk-platformtheme
qt6-gtk-platformtheme
qt6-qpa-plugins
qt6-svg-plugins
qt6-translations-l10n
qt6-wayland
qttranslations5-l10n
qtwayland5
uim-qt5
uim-qt5-immodule
uim-qt6
uim-qt6-immodule
EOF

log "Purge Unused Non American English Input"
clean_install << 'EOF'
xserver-xorg-input-all
xserver-xorg-input-libinput
libinput-bin
EOF
clean_purge << 'EOF'
xiterm+thai
ibus
ibus-gtk3
ibus-gtk4
ibus-hangul
uim
uim-common
uim-gtk3
uim-mozc
mozc-server
mozc-data
anthy
fcitx-config-common
fcitx-config-gtk
fcitx-frontend-all
fcitx-frontend-gtk2
fcitx-frontend-gtk3
fcitx-module-dbus
fcitx-module-kimpanel
fcitx-module-lua
fcitx-module-x11
fcitx-modules
libfcitx-config4
libfcitx-core0
libfcitx-gclient1
libfcitx-utils0
xserver-xorg-input-synaptics
im-config
EOF

log "Purge Unused Clipboard Manager"
clean_purge << 'EOF'
diodon
copyq
parcellite
rofi-greenclip
clipster
xsel
EOF

log "Purge Unused Polkit Stuff"
clean_purge << 'EOF'
gnome-system-tools
mate-polkit
mate-polkit-common
EOF

# protect_core_pkgs

log "Purge Unused Terminal Emulator"
clean_purge << 'EOF'
lxterminal
EOF

log "Purge Unused File Manager"
clean_purge << 'EOF'
pcmanfm
EOF

log "Purge Unused App Launcher"
clean_purge << 'EOF'
lxlauncher
EOF

log "Purge Unused Panel or Bar"
clean_purge << 'EOF'
lxpanel
EOF

log "Remove Default Keyring"
rm -f "$HOME/.local/share/keyrings/login.keyring"

log "Reset Config"
"$HOME/willyhorizont.github.io/linux-debian-lxde/reset.sh" >/dev/null 2>&1

log "Finish"

read -rp "Install complete. Reboot now? [y/N]: " REBOOT_ANS
if [[ "$REBOOT_ANS" =~ ^[Yy]$ ]]; then
    sudo reboot
fi
