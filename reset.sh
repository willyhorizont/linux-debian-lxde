#!/bin/sh

mkdir_xfce_config() {
    mkdir -p ~/.config/xfce4/
    mkdir -p ~/.config/xfce4/terminal/
    mkdir -p ~/.config/xfce4/panel/
    mkdir -p ~/.config/xfce4/panel/launcher-30/
    mkdir -p ~/.config/xfce4/xfconf/
    mkdir -p ~/.config/xfce4/xfconf/xfce-perchannel-xml/
}

"$HOME/.config/start-desktop.sh" --kill >/dev/null 2>&1

"$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-apps-provider.sh" --clear-cache >/dev/null 2>&1

# Reset Xfce Config
rm -rf ~/.config/xfce4/* ~/.config/xfce4/.[!.]* 2>/dev/null
mkdir_xfce_config

# Window Manager Config
mkdir -p ~/willyhorizont.github.io/.config/
cp ~/willyhorizont.github.io/linux-debian-lxde/.windowignore ~/willyhorizont.github.io/.config/.windowignore
mkdir -p ~/willyhorizont.github.io/.config/i3/
cp ~/willyhorizont.github.io/linux-debian-lxde/i3/.windowignore ~/willyhorizont.github.io/.config/i3/.windowignore

# Theme Config
mkdir -p ~/.config/gtk-3.0/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/gtk-3.0/gtk.css ~/.config/gtk-3.0/gtk.css
mkdir -p ~/.themes/XL/
cp -r ~/willyhorizont.github.io/linux-debian-lxde/.themes/XL/* ~/.themes/XL/

# FastFetch Config
mkdir -p ~/.config/fastfetch/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/fastfetch/config.jsonc ~/.config/fastfetch/config.jsonc

# Version Control Config
mkdir -p ~/.config/lazygit/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/lazygit/config.yml ~/.config/lazygit/config.yml

# Task Manager / Activity Monitor Config
mkdir -p ~/.config/btop/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/btop/btop.conf ~/.config/btop/btop.conf

# Notification Tools Config
mkdir -p ~/.config/dunst/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/dunst/dunstrc ~/.config/dunst/dunstrc

# General Terminal Emulator Config
touch ~/.profile
CMD_SET_CUR_DESKTOP='. "$HOME/willyhorizont.github.io/linux-debian-lxde/set-env.sh"'
grep -qxF "$CMD_SET_CUR_DESKTOP" ~/.profile || echo "$CMD_SET_CUR_DESKTOP" >> ~/.profile
cp ~/willyhorizont.github.io/linux-debian-lxde/.fzfrc ~/.fzfrc
cp ~/willyhorizont.github.io/linux-debian-lxde/.Xresources ~/.Xresources
xrdb -merge ~/.Xresources

# xfce4-terminal Terminal Emulator Config
mkdir_xfce_config
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-terminal.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-terminal.xml
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/terminal/accels.scm ~/.config/xfce4/terminal/accels.scm

# gnome-terminal Terminal Emulator Config

# tilix Terminal Emulator Config

# alacritty Terminal Emulator Config
mkdir -p ~/.config/alacritty/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/alacritty/alacritty.toml ~/.config/alacritty/alacritty.toml

# kitty Terminal Emulator Config

# tilda Terminal Emulator Config

# lxterminal Terminal Emulator Config
mkdir -p ~/.config/lxterminal/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/lxterminal/lxterminal.conf ~/.config/lxterminal/lxterminal.conf

# thunar File Manager Config
mkdir_xfce_config
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml

# caja File Manager Config
dconf load /org/mate/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/mate.ini"
dconf load /org/mate/caja/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/caja/caja.ini"

# pluma Text Editor Config

# gedit Text Editor Config

# geany Text Editor Config

# mousepad Text Editor Config

# gnome-text-editor Text Editor Config

# fresh Text Editor Config
mkdir -p ~/.config/fresh/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/fresh/config.json ~/.config/fresh/config.json

# firefox-esr Web Browser Config

# epiphany-browser Web Browser Config
dconf load /org/gnome/epiphany/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/gnome/epiphany/epiphany.ini"

# chromium Web Browser Config

# xfce-panel Desktop Config
mkdir_xfce_config
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel/launcher-30/xfce4-appfinder.desktop ~/.config/xfce4/panel/launcher-30/xfce4-appfinder.desktop

# xfce-panel Bar Or Panel Config
mkdir_xfce_config
cp -rf ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel/* ~/.config/xfce4/panel/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml

# plank Bar Or Panel Config
mkdir -p ~/.local/share/plank/themes/windows-7-or-10-style/
cp ~/willyhorizont.github.io/linux-debian-lxde/.local/share/plank/themes/windows-7-or-10-style/dock.theme ~/.local/share/plank/themes/windows-7-or-10-style/dock.theme
dconf load /net/launchpad/plank/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/net/launchpad/plank/plank.ini"

# polybar Bar Or Panel Config
mkdir -p ~/.config/polybar/
cp -r ~/willyhorizont.github.io/linux-debian-lxde/.config/polybar/* ~/.config/polybar/

# rofi App Launcher Config
mkdir -p ~/.config/rofi/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/rofi/config.rasi ~/.config/rofi/config.rasi

# xfce4-appfinder App Launcher Config
mkdir_xfce_config
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-appfinder.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-appfinder.xml

# synapse App Launcher Config
mkdir -p ~/.config/synapse/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/synapse/config.json ~/.config/synapse/config.json

# kupfer App Launcher Config
mkdir -p ~/.config/kupfer/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/kupfer/kupfer.cfg ~/.config/kupfer/kupfer.cfg

"$HOME/willyhorizont.github.io/linux-debian-lxde/style-selector.sh" --default >/dev/null 2>&1

"$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
