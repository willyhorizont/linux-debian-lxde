#!/bin/bash

protect_core_pkgs() {
    "$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Protect Core Desktop Packages"
    LS_PKG=(
        "xorg"
        "xserver-xorg"
        "openbox"
        "obconf"
        "lightdm"
        "lightdm-gtk-greeter"
        "lxpolkit"
        "openbox-lxde-session"
        "lxde-common"
        "lxde-settings-daemon"
        "lxsession"
        "lxsession-logout"
        "lxrandr"
        "lxappearance"
        "lxappearance-obconf"
        "lxinput"
        "lxmenu-data"
        "libmenu-cache-bin"
    )
    "$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"
}

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Start"

sudo apt update

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Setup Closest Fastest Mirror"
LS_PKG=(
    "netselect-apt"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

TMP_SOURCES=$(mktemp)
sudo netselect-apt -n -a "$(dpkg --print-architecture)" trixie -o "$TMP_SOURCES"

CLOSEST_FASTEST_MIRROR=$(awk '/^deb / {print $2; exit}' "$TMP_SOURCES")
rm -f "$TMP_SOURCES"

if [ -n "$CLOSEST_FASTEST_MIRROR" ]; then
    "$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Closest Fastest Mirror found: $CLOSEST_FASTEST_MIRROR"
    if [ -f "/etc/apt/sources.list.d/debian.sources" ]; then
        sudo cp -n /etc/apt/sources.list.d/debian.sources /etc/apt/sources.list.d/debian.sources.bak
        sudo sed -i -E "s|^URIs: https?://[^/]+/debian/?|URIs: $CLOSEST_FASTEST_MIRROR|" /etc/apt/sources.list.d/debian.sources
    elif [ -f "/etc/apt/sources.list" ]; then
        sudo cp -n /etc/apt/sources.list /etc/apt/sources.list.bak
        sudo sed -i -E "s|https?://[^/]+/debian/?|$CLOSEST_FASTEST_MIRROR|g" /etc/apt/sources.list
    fi
fi

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "System Upgrade"
sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y --purge

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Config editor"
LS_PKG=(
    "dconf-cli"
    "libglib2.0-bin"
    "dconf-gsettings-backend"
    "gsettings-desktop-schemas"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Utility Tools"
LS_PKG=(
    "curl"
    "ca-certificates"
    "wmctrl"
    "xdotool"
    "x11-utils" # xprop
    "bc"
    "jq"
    "ffmpeg"
    "imagemagick"
    # "xcape"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Text Editor"
LS_PKG=(
    # mandatory
    "nano"

    # Neovim
    "neovim"

    # Vim
    "vim"

    # Micro
    "micro"

    # Geany (GNOME)
    "geany"
    "geany-plugin-commander"
    "geany-plugins"

    # Gedit (GNOME)
    "gedit"
    "gedit-plugin-multi-edit"
    "gedit-plugin-code-comment"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"
# Fix Neovim
GH_HOST="github.com"
REPO_PATH="savq/paq-nvim.git"
TARGET_DIR="$HOME/.local/share/nvim/site/pack/paqs/start/paq-nvim"
rm -rf "$TARGET_DIR"
git clone --depth=1 "https://${GH_HOST}/${REPO_PATH}" "$TARGET_DIR"
# Install Lite XL Text Editor
# (
#     GH_API="github.com"
#     GH_REPO="lite-xl/lite-xl"
#     LATEST_URL=$(curl -fsSL "https://${GH_API}/repos/${GH_REPO}/releases/latest" | jq -r '.assets[] | select(.name | test("addons-linux-x86_64-portable\\.tar\\.gz$")) | .browser_download_url' | head -n1)
#     if [ -n "$LATEST_URL" ] && [ "$LATEST_URL" != "null" ]; then
#         TMP_DIR=$(mktemp -d)
#         if curl -fsSL "$LATEST_URL" -o "$TMP_DIR/lite-xl.tar.gz"; then
#             tar -xzf "$TMP_DIR/lite-xl.tar.gz" -C "$TMP_DIR"
#             rm -rf "$HOME/.local/share/lite-xl" "$HOME/.local/bin/lite-xl"
#             mkdir -p "$HOME/.local/bin" "$HOME/.local/share/lite-xl"
#             cp "$TMP_DIR/lite-xl/lite-xl" "$HOME/.local/bin/"
#             cp -r "$TMP_DIR/lite-xl/data/"* "$HOME/.local/share/lite-xl/"
#             chmod +x "$HOME/.local/bin/lite-xl"
#             if ! grep -q '\.local/bin' "$HOME/.bashrc" 2>/dev/null; then
#                 echo 'export PATH="$PATH:$HOME/.local/bin"' >> "$HOME/.bashrc"
#             fi
#             command -v xdg-desktop-menu >/dev/null 2>&1 && xdg-desktop-menu forceupdate >/dev/null 2>&1 || true
#         else
#             "$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "WARNING: Lite XL failed to download"
#         fi
#         rm -rf "$TMP_DIR"
#     else
#         "$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "WARNING: Lite XL release URL not found"
#     fi
# )

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Terminal Emulator"
LS_PKG=(
    "fastfetch"
    "fzf"

    "xfce4-terminal"
    "tilix"
    "alacritty"
    "kitty"

    # "blackbox-terminal"
    # "terminator"
    # "gnome-console"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Version Control"
LS_PKG=(
    "git"
    "gh"
    "diffutils"

    "diffuse"
    "tkdiff"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Font"
LS_PKG=(
    "fonts-jetbrains-mono"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Cursor Theme"
LS_PKG=(
    "dmz-cursor-theme"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"
sudo update-alternatives --set x-cursor-theme /usr/share/icons/DMZ-White/cursor.theme

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Icon Theme"
LS_PKG=(
    "hicolor-icon-theme"
    "breeze-icon-theme"
    "adwaita-icon-theme"
    "papirus-icon-theme"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Widget Theme"
LS_PKG=(
    "breeze-gtk-theme"
    "gnome-themes-extra"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Brightness control"
LS_PKG=(
    "brightnessctl"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Cron"
LS_PKG=(
    "cron"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Blue Light Filter"
LS_PKG=(
    "xsct"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Audio Tools"
LS_PKG=(
    "pipewire-audio"
    "pipewire-pulse"
    "pulseaudio-utils"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Bluetooth Tools"
LS_PKG=(
    "bluez"
    "bluez-tools"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Compositor"
LS_PKG=(
    "picom"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Desktop Manager"
LS_PKG=(
    "hsetroot"

    "nemo"
    "spacefm"
    "pcmanfm"
    "xfdesktop4"
    "caja"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install File Manager"
LS_PKG=(
    "thunar"
    "nemo"
    "pcmanfm"
    "caja"

    "tumbler" # thumbnailer for thunar
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Screensaver"
LS_PKG=(
    "xpenguins"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Web Browser"
LS_PKG=(
    "firefox-esr"
    "chromium"
    # "epiphany-browser"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"
curl -fsSL https://dl.brave.com/install.sh | sh >/dev/null || "$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "WARNING: Brave Web Browser failed to install"
bash "$HOME/willyhorizont.github.io/linux-debian-lxde/download-web-browser-vivaldi.sh" >/dev/null || "$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "WARNING: Vivaldi Web Browser failed to install"
if curl -fsSL https://linux.firefox.com | sh -s -- -y >/dev/null; then
    sudo sed -i 's/Pin-Priority: 1000/Pin-Priority: 500/' /etc/apt/preferences.d/mozilla
else
    "$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "WARNING: Firefox Web Browser failed to install"
fi

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Task Manager / Activity Monitor"
LS_PKG=(
    "lxtask"
    "btop"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Calendar"
LS_PKG=(
    "calcurse"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Calculator"
LS_PKG=(
    "galculator"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Panel or Bar"
LS_PKG=(
    "xfce4-panel"
    "xfce4-whiskermenu-plugin"
    "xfce4-docklike-plugin"
    "xfce4-genmon-plugin"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install App Launcher"
LS_PKG=(
    "rofi"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install App Power Tools"
LS_PKG=(
    "power-profiles-daemon"
    "acpi"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Notification Manager"
LS_PKG=(
    "dunst"
    "libnotify-bin"
    "inotify-tools"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Locker"
LS_PKG=(
    "xprintidle"
    "xtrlock"
    "xss-lock"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Video Player"
LS_PKG=(
    "mpv"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Audio Player"
LS_PKG=(
    "lxmusic"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Image Viewer"
LS_PKG=(
    "gpicview"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Torrent Download Manager"
LS_PKG=(
    "transmission-gtk"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Clipboard Manager"
LS_PKG=(
    "xclip"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Tiling Window Manager"
LS_PKG=(
    "i3-wm"
    # "autotiling"

    "awesome"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Enable Reverse Scroll and Turn On Touchpad Tapping"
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

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Disable Screen Blank"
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

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Disable Mouse Acceleration"
sudo tee /etc/X11/xorg.conf.d/50-mouse-acceleration.conf > /dev/null << 'EOF'
Section "InputClass"
    Identifier "My Pointer Acceleration Override"
    MatchIsPointer "yes"
    Driver "libinput"
    Option "AccelProfile" "flat"
EndSection
EOF

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Disable Camera Startup"
echo "blacklist uvcvideo" | sudo tee /etc/modprobe.d/block-camera.conf > /dev/null

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Disable Printer Service"
LS_SVC=(
    "cups-browsed.service"
    "cups.service"
    "cups.path"
    "cups.socket"
    "avahi-daemon.service"
    "avahi-daemon.socket"
)
(( ${#LS_SVC[@]} > 0 )) && sudo systemctl disable --now "${LS_SVC[@]}" 2>/dev/null || true

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Disable Modem Service"
sudo systemctl disable --now ModemManager.service 2>/dev/null || true

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Setup Locker"
LS_PKG=(
    "lxlock"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"
sudo ln -sf /usr/bin/xtrlock /usr/bin/lxlock

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Setup Display Manager"
sudo mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d/
sudo tee /etc/lightdm/lightdm-gtk-greeter.conf.d/99-custom.conf > /dev/null << 'EOF'
[greeter]
hide-user-image=true
indicators=~host;~spacer;~clock;~spacer;~session;~power
clock-format=%a, %d %b %Y | %I:%M:%S %p
EOF

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Setup Flatpak"
LS_PKG=(
    "flatpak"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Install Flatpak Apps"
LS_FLATPKG=(
    # Inkscape
    "org.inkscape.Inkscape"

    # GIMP
    "org.gimp.GIMP"

    # Epiphany GNOME Web Browser
    "org.gnome.Epiphany"

    # CudaText Text Editor
    "io.github.cudatext.CudaText-Qt"

    # NotepadNext Text Editor
    "com.github.dail8859.NotepadNext"

    # Screenshot Tools
    "org.flameshot.Flameshot"

    # OBS Studio Screenrecorder
    "com.obsproject.Studio"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/flatinst.sh" -y "${LS_FLATPKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge GUI User Management Tools"
LS_PKG=(
    "libuser1"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"
LS_PKG=(
    "usermode"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Network Manager Applet"
LS_PKG=(
    "network-manager"
    "libmm-glib0"
    "libndp0"
    "libnm0"
    "libteamdctl0"
    "dns-root-data"
    "dnsmasq-base"
    "libnma-common"
    "libnma0"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"
LS_PKG=(
    "network-manager-applet"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Dictionary stuff"
LS_PKG=(
    "goldendict-ng"
    "kasumi"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Video Player"
LS_PKG=(
    "mplayer"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Power Indicator Applet"
LS_PKG=(
    "fdpowermon"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Scanner Tools"
LS_PKG=(
    "xsane"
    "sane-utils"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Printer Stuff"
LS_PKG=(
    "system-config-printer"
    "system-config-printer-common"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge GUI Package Manager"
LS_PKG=(
    "synaptic"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Torrent Download Manager"
LS_PKG=(
    "deluge"
    "deluge-common"
    "deluge-gtk"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Screenshot Tools"
LS_PKG=(
    "gnome-screenshot"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Locker"
LS_PKG=(
    "light-locker"
    "xscreensaver"
    "gnome-screensaver"
    "slock"
    "xlock"
    "i3lock"
    "slimlock"
    "xsecurelock"
    "suckless-tools"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Qt"
LS_PKG=(
    "fcitx-frontend-qt5"
    "fcitx-frontend-qt6"
    "fcitx5-config-qt"
    "fcitx5-frontend-qt5"
    "fcitx5-frontend-qt6"
    "libfcitx-qt5-1"
    "libfcitx-qt5-data"
    "libfcitx5-qt-data"
    "libfcitx5-qt1"
    "libfcitx5-qt6-1"
    "libkf6dbusaddons-bin"
    "libkf6dbusaddons-data"
    "libkf6dbusaddons6"
    "libkf6itemviews-data"
    "libkf6itemviews6"
    "libkf6widgetsaddons-data"
    "libkf6widgetsaddons6"
    "libqt5core5t64"
    "libqt5dbus5t64"
    "libqt5gui5t64"
    "libqt5network5t64"
    "libqt5positioning5"
    "libqt5printsupport5t64"
    "libqt5qml5"
    "libqt5qmlmodels5"
    "libqt5quick5"
    "libqt5quickwidgets5"
    "libqt5svg5"
    "libqt5waylandclient5"
    "libqt5waylandcompositor5"
    "libqt5webchannel5"
    "libqt5webengine-data"
    "libqt5webenginecore5"
    "libqt5webenginewidgets5"
    "libqt5widgets5t64"
    "libqt5x11extras5"
    "libqt6core6t64"
    "libqt6dbus6"
    "libqt6gui6"
    "libqt6network6"
    "libqt6opengl6"
    "libqt6qml6"
    "libqt6qmlmeta6"
    "libqt6qmlmodels6"
    "libqt6qmlworkerscript6"
    "libqt6quick6"
    "libqt6svg6"
    "libqt6waylandclient6"
    "libqt6waylandcompositor6"
    "libqt6widgets6"
    "libqt6wlshellintegration6"
    "qt5-gtk-platformtheme"
    "qt6-gtk-platformtheme"
    "qt6-qpa-plugins"
    "qt6-svg-plugins"
    "qt6-translations-l10n"
    "qt6-wayland"
    "qttranslations5-l10n"
    "qtwayland5"
    "uim-qt5"
    "uim-qt5-immodule"
    "uim-qt6"
    "uim-qt6-immodule"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Non American English Input"
LS_PKG=(
    "xserver-xorg-input-all"
    "xserver-xorg-input-libinput"
    "libinput-bin"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/minstall.sh" -y "${LS_PKG[@]}"
LS_PKG=(
    "xiterm+thai"
    "ibus"
    "ibus-gtk3"
    "ibus-gtk4"
    "ibus-hangul"
    "uim"
    "uim-common"
    "uim-gtk3"
    "uim-mozc"
    "mozc-server"
    "mozc-data"
    "anthy"
    "fcitx-config-common"
    "fcitx-config-gtk"
    "fcitx-frontend-all"
    "fcitx-frontend-gtk2"
    "fcitx-frontend-gtk3"
    "fcitx-module-dbus"
    "fcitx-module-kimpanel"
    "fcitx-module-lua"
    "fcitx-module-x11"
    "fcitx-modules"
    "libfcitx-config4"
    "libfcitx-core0"
    "libfcitx-gclient1"
    "libfcitx-utils0"
    "xserver-xorg-input-synaptics"
    "im-config"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Clipboard Manager"
LS_PKG=(
    "diodon"
    "copyq"
    "parcellite"
    "rofi-greenclip"
    "clipster"
    "xsel"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Polkit Stuff"
LS_PKG=(
    "gnome-system-tools"
    "mate-polkit"
    "mate-polkit-common"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

# protect_core_pkgs

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Terminal Emulator"
LS_PKG=(
    "lxterminal"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused App Launcher"
LS_PKG=(
    "lxlauncher"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Panel or Bar"
LS_PKG=(
    "lxpanel"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Purge Unused Spell Checker"
LS_PKG=(
    "hspell"
    "hspell-gui"
)
"$HOME/willyhorizont.github.io/linux-debian-lxde/purgex.sh" -y "${LS_PKG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Reset Config"
"$HOME/willyhorizont.github.io/linux-debian-lxde/reset.sh" >/dev/null 2>&1
nvim --headless -c 'autocmd User PaqDoneInstall quitall' -c 'PaqInstall' >/dev/null 2>&1 || true

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Finish"

read -rp "Install complete. Reboot now? [y/N]: " REBOOT_ANS
if [[ "$REBOOT_ANS" =~ ^[Yy]$ ]]; then
    sudo reboot
fi
