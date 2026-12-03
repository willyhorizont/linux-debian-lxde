#!/bin/bash

VIEW_ALL_POSSIBLE_VALUE=false

mkdir_xfce_config() {
    mkdir -p ~/.config/xfce4/
    mkdir -p ~/.config/xfce4/terminal/
    mkdir -p ~/.config/xfce4/panel/
    mkdir -p ~/.config/xfce4/panel/launcher-30/
    mkdir -p ~/.config/xfce4/xfconf/
    mkdir -p ~/.config/xfce4/xfconf/xfce-perchannel-xml/
}

"$HOME/.config/start-desktop.sh" --kill >/dev/null 2>&1

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Setup Shell Prompt"
python3 "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-shell-prompt.py" # ~/.bashrc
sudo python3 "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-shell-prompt.py" # /root/.bashrc
source "$HOME/.bashrc"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Disable Unused Heavy Service"
LS_SVC=(
    "localsearch-3.service"
    "localsearch-control-3.service"
    "localsearch-writeback-3.service"
    "tinysparql-xdg-portal-3.service"
    "tinysparql-miner-fs-3.service"
    "tinysparql-miner-fs-control-3.service"
    "tracker-miner-fs-3.service"
    "tracker-extract-3.service"
)
(( ${#LS_SVC[@]} > 0 )) && systemctl --user mask "${LS_SVC[@]}" >/dev/null 2>&1
localsearch daemon -k 2>/dev/null || true
tinysparql daemon -k 2>/dev/null || true
tracker3 daemon -k 2>/dev/null || true

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Enable Audio Tools Service"
systemctl --user daemon-reload
LS_SVC=(
    "pulseaudio.service"
    "pulseaudio.socket"
)
(( ${#LS_SVC[@]} > 0 )) && systemctl --user --now disable "${LS_SVC[@]}" 2>/dev/null || true
LS_SVC=(
    "pipewire.service"
    "pipewire.socket"
    "pipewire-pulse.service"
    "pipewire-pulse.socket"
    "wireplumber.service"
)
(( ${#LS_SVC[@]} > 0 )) && systemctl --user --now enable "${LS_SVC[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Disable Docker Service"
LS_SVC=(
    "docker.service"
    "containerd.service"
)
(( ${#LS_SVC[@]} > 0 )) && sudo systemctl disable --now "${LS_SVC[@]}" 2>/dev/null || true
sudo systemctl enable --now docker.socket 2>/dev/null || true

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Enable Cron Service"
sudo systemctl enable --now cron

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Setup Blue Light Filter"
{
    crontab -l 2>/dev/null | grep -v "blu-lght-fltr.sh" || true
    cat << 'EOF'
*/5 * * * * DISPLAY=:0 XAUTHORITY=$HOME/.Xauthority "$HOME/willyhorizont.github.io/linux-debian-lxde/blu-lght-fltr.sh" >/dev/null 2>&1
EOF
} | crontab -

"$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-apps-provider.sh" --clear-cache >/dev/null 2>&1

# Notification Manager Config
mkdir -p ~/.config/dunst/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/dunst/dunstrc ~/.config/dunst/dunstrc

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

# Reset Xfce Config
rm -rf ~/.config/xfce4/* ~/.config/xfce4/.[!.]* 2>/dev/null
mkdir_xfce_config

# Reset MATE Config
[ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.mate"
for SCHM in $(gsettings list-schemas | grep "^org\.mate"); do gsettings reset-recursively "$SCHM"; done
dconf load /org/mate/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/mate.ini"

# Reset Cinnamon Config
[ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.cinnamon\."
for SCHM in $(gsettings list-schemas | grep "^org\.cinnamon"); do gsettings reset-recursively "$SCHM"; done
dconf load /org/cinnamon/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/cinnamon/cinnamon.ini"

# btop Task Manager / Activity Monitor Config
mkdir -p ~/.config/btop/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/btop/btop.conf ~/.config/btop/btop.conf

# lxtask Task Manager / Activity Monitor Config
# TODO

setup_terminal_emulator_config() {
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
    # TODO

    # tilix Terminal Emulator Config
    # TODO

    # alacritty Terminal Emulator Config
    mkdir -p ~/.config/alacritty/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/alacritty/alacritty.toml ~/.config/alacritty/alacritty.toml

    # kitty Terminal Emulator Config
    # TODO

    # # tilda Terminal Emulator Config

    # # guake Terminal Emulator Config
}
setup_terminal_emulator_config

setup_text_editor_config() {
    # pluma Text Editor Config
    # TODO

    # gedit Text Editor Config
    # TODO

    # geany Text Editor Config
    # TODO

    # fresh Text Editor Config
    mkdir -p ~/.config/fresh/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/fresh/config.json ~/.config/fresh/config.json

    # Visual Studio Code Text Editor Config
}
setup_text_editor_config

setup_file_manager_config() {
    # thunar File Manager Config
    mkdir_xfce_config
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml

    # caja File Manager Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.mate\.caja"
    for SCHM in $(gsettings list-schemas | grep "^org\.mate\.caja"); do gsettings reset-recursively "$SCHM"; done
    dconf load /org/mate/caja/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/caja/caja.ini"

    # nemo File Manager Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.nemo"
    for SCHM in $(gsettings list-schemas | grep "^org\.nemo"); do gsettings reset-recursively "$SCHM"; done
    dconf load /org/nemo/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/nemo/nemo.ini"
}
setup_file_manager_config

setup_desktop_manager_config() {
    cat << EOF > "$HOME/willyhorizont.github.io/.config/desktop-manager.sh"
xfdesktop                                     # double click on desktop icon open thunar file manager, RAM usage DM+FM ~70MB+~70MB
# caja --force-desktop --no-default-window      # double click on desktop icon open caja file manager, RAM usage DM Only ~60MB and DM+FM ~80MB total
# nemo-desktop                                  # double click on desktop icon open default file manager, RAM usage DM+FM ~60MB+~60MB
# pcmanfm --desktop                             # double click on desktop icon open pcmanfm file manager where pcmanfm can not remember pref per dir, RAM usage DM Only ~60MB and DM+FM ~60MB total
EOF
    # xfdesktop4 Desktop Config
    mkdir_xfce_config
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

    # caja Desktop Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.mate\.caja"
    for SCHM in $(gsettings list-schemas | grep "^org\.mate\.caja"); do gsettings reset-recursively "$SCHM"; done
    dconf load /org/mate/caja/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/caja/caja.ini"
    gsettings set org.mate.background picture-filename "$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg"
    gsettings set org.mate.background picture-options "zoom"

    # nemo Desktop Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.nemo"
    for SCHM in $(gsettings list-schemas | grep "^org\.nemo"); do gsettings reset-recursively "$SCHM"; done
    dconf load /org/nemo/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/nemo/nemo.ini"
    gsettings set org.cinnamon.desktop.background picture-uri "file://$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg"
    gsettings set org.cinnamon.desktop.background picture-options "zoom"

    # pcmanfm Desktop Config
    mkdir -p ~/.config/pcmanfm/default/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/pcmanfm/default/desktop-items-0.conf ~/.config/pcmanfm/default/desktop-items-0.conf
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/pcmanfm/default/pcmanfm.conf ~/.config/pcmanfm/default/pcmanfm.conf
}
setup_desktop_manager_config

setup_bar_panel_config() {
    cat << EOF > "$HOME/willyhorizont.github.io/.config/bar-panel.sh"
xfce4-panel
# tint2
EOF
    # xfce-panel Panel Or Bar Config
    mkdir_xfce_config
    cp -rf ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel/* ~/.config/xfce4/panel/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml
}
setup_bar_panel_config

setup_app_launcher_config() {
    cat << EOF > "$HOME/willyhorizont.github.io/.config/app-launcher.sh"
xfce4-whiskermenu-plugin # xfce4-popup-whiskermenu
# rofi
# xfce4-appfinder
# synapse
# kupfer
EOF

    # xfce4-popup-whiskermenu xfce4-whiskermenu-plugin App Launcher Config
    # already covered in xfce-panel Panel Or Bar Config

    # rofi App Launcher Config
    mkdir -p ~/.config/rofi/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/rofi/config.rasi ~/.config/rofi/config.rasi

    # xfce4-appfinder App Launcher Config
    mkdir_xfce_config
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-appfinder.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-appfinder.xml
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel/launcher-30/xfce4-appfinder.desktop ~/.config/xfce4/panel/launcher-30/xfce4-appfinder.desktop

    # synapse App Launcher Config
    mkdir -p ~/.config/synapse/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/synapse/config.json ~/.config/synapse/config.json

    # kupfer App Launcher Config
    mkdir -p ~/.config/kupfer/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/kupfer/kupfer.cfg ~/.config/kupfer/kupfer.cfg
}
setup_app_launcher_config

setup_web_browser_config() {
    # firefox-esr Web Browser Config
    # TODO

    # epiphany-browser Web Browser Config
    for SCHM in $(gsettings list-schemas | grep "^org\.gnome\.epiphany"); do gsettings reset-recursively "$SCHM"; done
    dconf load /org/gnome/epiphany/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/gnome/epiphany/epiphany.ini"

    # chromium Web Browser Config
    # TODO

    # brave Web Browser Config

    # vivaldi Web Browser Config
}
setup_web_browser_config

setup_archived_config() {
    # plank Bar Or Panel Config
    mkdir -p ~/.local/share/plank/themes/windows-7-or-10-style/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.local/share/plank/themes/windows-7-or-10-style/dock.theme ~/.local/share/plank/themes/windows-7-or-10-style/dock.theme
    dconf load /net/launchpad/plank/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/net/launchpad/plank/plank.ini"

    # lxterminal Terminal Emulator Config
    mkdir -p ~/.config/lxterminal/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/lxterminal/lxterminal.conf ~/.config/lxterminal/lxterminal.conf
}
setup_archived_config

"$HOME/willyhorizont.github.io/linux-debian-lxde/style-selector.sh" --default >/dev/null 2>&1

"$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
