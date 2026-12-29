#!/bin/bash

SYNC_WM_CONF_ONLY=false

for arg in "$@"; do
    if [ "$arg" = "--sync-wm-config-only" ]; then
        SYNC_WM_CONF_ONLY=true
        break
    fi
done

setup_window_manager_config() {
    # LXDE Config
    mkdir -p "$HOME/.config/lxsession/LXDE/"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/.config/lxsession/LXDE/desktop.conf" "$HOME/.config/lxsession/LXDE/desktop.conf"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/.config/lxsession/LXDE/autostart" "$HOME/.config/lxsession/LXDE/autostart"

    # openbox Window Manager Config
    mkdir -p "$HOME/.config/openbox/"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/.config/openbox/autostart" "$HOME/.config/openbox/autostart"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/.config/openbox/rc.xml" "$HOME/.config/openbox/lxde-rc.xml"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/.config/openbox/rc.xml" "$HOME/.config/openbox/rc.xml"

    # i3 Window Manager Config
    mkdir -p "$HOME/.config/i3/"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/.config/i3/config" "$HOME/.config/i3/config"

    # awesome Window Manager Config
    mkdir -p "$HOME/.config/awesome/"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/.config/awesome/rc.lua" "$HOME/.config/awesome/rc.lua"
    mkdir -p ~/.config/awesome/themes/xl
    cp -r ~/Codes/linux-debian-lxde/.config/awesome/themes/xl ~/.config/awesome/themes
    case "$DESKTOP_SESSION" in
        awesome)
            command -v awesome >/dev/null 2>&1 && awesome -k
            ;;
        *)
            ;;
    esac

    # Window Manager ignore Config
    mkdir -p ~/willyhorizont.github.io/.config/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.windowignore ~/willyhorizont.github.io/.config/.windowignore
    mkdir -p ~/willyhorizont.github.io/.config/i3/
    cp ~/willyhorizont.github.io/linux-debian-lxde/i3/.windowignore ~/willyhorizont.github.io/.config/i3/.windowignore
    mkdir -p ~/willyhorizont.github.io/.config/awesome/
    cp ~/willyhorizont.github.io/linux-debian-lxde/awesome/.windowignore ~/willyhorizont.github.io/.config/awesome/.windowignore
}

if [ "$SYNC_WM_CONF_ONLY" = true ]; then
    setup_window_manager_config
    exit 0
fi

setup_window_manager_config

VIEW_ALL_POSSIBLE_VALUE=false

safe_set_gsettings() {
    local SCHEMA="$1"
    local KEY="$2"
    local VALUE="$3"
    local GS_CMD="${GS:-gsettings}"
    if $GS_CMD list-keys "$SCHEMA" 2>/dev/null | grep -qx -- "$KEY"; then
        $GS_CMD set "$SCHEMA" "$KEY" "$VALUE" 2>/dev/null
    fi
}

mkdir_xfce_config() {
    mkdir -p ~/.config/xfce4/
    mkdir -p ~/.config/xfce4/terminal/
    mkdir -p ~/.config/xfce4/panel/
    mkdir -p ~/.config/xfce4/panel/launcher-31/
    mkdir -p ~/.config/xfce4/panel/launcher-32/
    mkdir -p ~/.config/xfce4/panel/launcher-61/
    mkdir -p ~/.config/xfce4/xfconf/
    mkdir -p ~/.config/xfce4/xfconf/xfce-perchannel-xml/
}

"$HOME/willyhorizont.github.io/linux-debian-lxde/start-desktop.sh" --kill >/dev/null 2>&1

"$HOME/willyhorizont.github.io/linux-debian-lxde/log.sh" "Setup Shell Prompt"
python3 "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-shell-prompt.py"       # ~/.bashrc
sudo python3 "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-shell-prompt.py"  # /root/.bashrc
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
localsearch daemon -k >/dev/null 2>&1 || true
tinysparql daemon -k >/dev/null 2>&1 || true
tracker3 daemon -k >/dev/null 2>&1 || true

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

# Theme Config
mkdir -p ~/.config/gtk-3.0/
"$HOME/willyhorizont.github.io/linux-debian-lxde/cp-and-replace-user-home.sh" ~/willyhorizont.github.io/linux-debian-lxde/.config/gtk-3.0/gtk.css ~/.config/gtk-3.0/gtk.css
mkdir -p ~/.config/gtk-4.0/
"$HOME/willyhorizont.github.io/linux-debian-lxde/cp-and-replace-user-home.sh" ~/willyhorizont.github.io/linux-debian-lxde/.config/gtk-4.0/gtk.css ~/.config/gtk-4.0/gtk.css
rm -rf ~/.themes/XL/
mkdir -p ~/.themes/XL/
cp -r ~/willyhorizont.github.io/linux-debian-lxde/.themes/XL/. ~/.themes/XL/
rm -rf ~/.themes/XL/icons/
mkdir -p ~/.themes/XL/icons/
cp -r ~/willyhorizont.github.io/linux-debian-lxde/.themes/XL/icons/. ~/.themes/XL/icons/
rm -rf ~/.xpenguins/themes/Penguins-Micro/
mkdir -p ~/.xpenguins/themes/Penguins-Micro/
cp -r ~/willyhorizont.github.io/linux-debian-lxde/.xpenguins/themes/Penguins-Micro/. ~/.xpenguins/themes/Penguins-Micro/
if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user \
        --filesystem=xdg-config/gtk-4.0:ro \
        --filesystem=xdg-config/gtk-3.0:ro \
        --filesystem=~/.themes:ro
fi

# FastFetch Config
mkdir -p ~/.config/fastfetch/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/fastfetch/config.jsonc ~/.config/fastfetch/config.jsonc

# Reset Fav Apps Config
cp "$HOME/willyhorizont.github.io/linux-debian-lxde/fav-apps.txt" "$HOME/willyhorizont.github.io/.config/fav-apps.txt"

# Reset Xfce Config
rm -rf ~/.config/xfce4/* ~/.config/xfce4/.[!.]* 2>/dev/null
mkdir_xfce_config

# Reset MATE Config
[ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.mate"
dconf reset -f /org/mate/
dconf load /org/mate/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/mate.ini"

# Reset Cinnamon Config
[ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.cinnamon\."
dconf reset -f /org/cinnamon/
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

    # tilix Terminal Emulator Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^com\.gexperts\.Tilix"
    dconf reset -f /com/gexperts/Tilix/
    dconf load /com/gexperts/Tilix/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/com/gexperts/Tilix/tilix.ini"

    # alacritty Terminal Emulator Config
    mkdir -p ~/.config/alacritty/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/alacritty/alacritty.toml ~/.config/alacritty/alacritty.toml

    # kitty Terminal Emulator Config
    mkdir -p ~/.config/kitty/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/kitty/kitty.conf ~/.config/kitty/kitty.conf

    if false; then
        true
    elif command -v xfce4-terminal >/dev/null 2>&1; then
        sudo update-alternatives --set x-terminal-emulator /usr/bin/xfce4-terminal.wrapper
    elif command -v tilix >/dev/null 2>&1; then
        sudo update-alternatives --set x-terminal-emulator /usr/bin/tilix.wrapper 2>/dev/null || \
        sudo update-alternatives --set x-terminal-emulator /usr/bin/tilix
    elif command -v alacritty >/dev/null 2>&1; then
        sudo update-alternatives --set x-terminal-emulator /usr/bin/alacritty
    elif command -v kitty >/dev/null 2>&1; then
        sudo update-alternatives --set x-terminal-emulator /usr/bin/kitty
    fi
}
setup_terminal_emulator_config

setup_text_editor_config() {
    # Neovim Text Editor Config
    #  cp ~/willyhorizont.github.io/linux-debian-lxde/.config/nvim/init.lua ~/.config/nvim/init.lua
    #  cp ~/willyhorizont.github.io/linux-debian-lxde/.config/nvim/init.vim ~/.config/nvim/init.vim
    # TODO

    # Vim Text Editor Config
    #  cp ~/willyhorizont.github.io/linux-debian-lxde/.vimrc ~/.vimrc
    #  cp ~/willyhorizont.github.io/linux-debian-lxde/.vim/vimrc ~/.vim/vimrc
    # TODO

    # micro Text Editor Config
    mkdir -p ~/.config/micro/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/micro/settings.json ~/.config/micro/settings.json

    # geany Text Editor Config
    mkdir -p ~/.config/geany/colorschemes/
    if [ -z "$(ls -A ~/.config/geany/colorschemes/ 2>/dev/null)" ]; then
        GIT_HOST="https://github.com"
        REPO_PATH="geany/geany-themes.git"
        TMP_DIR=$(mktemp -d)
        git clone --depth 1 "${GIT_HOST}/${REPO_PATH}" "$TMP_DIR"
        cp "$TMP_DIR"/colorschemes/*.conf ~/.config/geany/colorschemes/
        rm -rf "$TMP_DIR"
    fi
    mkdir -p ~/.config/geany/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/geany/geany.conf ~/.config/geany/geany.conf

    # gedit Text Editor Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.gnome\.gedit"
    dconf reset -f /org/gnome/gedit/
    dconf load /org/gnome/gedit/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/gnome/gedit/gedit.ini"

    if false; then
        true
    elif command -v micro >/dev/null 2>&1; then
        xdg-mime default micro.desktop text/plain
    elif command -v geany >/dev/null 2>&1; then
        xdg-mime default geany.desktop text/plain
    elif command -v gedit >/dev/null 2>&1; then
        xdg-mime default org.gnome.gedit.desktop text/plain
    fi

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

    # nemo File Manager Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.nemo"
    dconf reset -f /org/nemo/
    dconf load /org/nemo/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/nemo/nemo.ini"

    # pcmanfm File Manager Config
    mkdir -p ~/.config/pcmanfm/default/
    "$HOME/willyhorizont.github.io/linux-debian-lxde/cp-and-replace-user-home.sh" ~/willyhorizont.github.io/linux-debian-lxde/.config/pcmanfm/default/desktop-items-0.conf ~/.config/pcmanfm/default/desktop-items-0.conf
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/pcmanfm/default/pcmanfm.conf ~/.config/pcmanfm/default/pcmanfm.conf
    "$HOME/willyhorizont.github.io/linux-debian-lxde/cp-and-replace-user-home.sh" ~/willyhorizont.github.io/linux-debian-lxde/.config/libfm/dir-settings.conf ~/.config/libfm/dir-settings.conf
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/libfm/libfm.conf ~/.config/libfm/libfm.conf

    # caja File Manager Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.mate\.caja"
    dconf reset -f /org/mate/caja/
    dconf load /org/mate/caja/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/caja/caja.ini"

    if false; then
        true
    elif command -v thunar >/dev/null 2>&1; then
        xdg-mime default thunar.desktop inode/directory
    elif command -v nemo >/dev/null 2>&1; then
        xdg-mime default nemo.desktop inode/directory
    elif command -v pcmanfm >/dev/null 2>&1; then
        xdg-mime default pcmanfm.desktop inode/directory
    elif command -v caja >/dev/null 2>&1; then
        xdg-mime default caja-browser.desktop inode/directory
    fi
}
setup_file_manager_config

setup_desktop_manager_config() {
    DESKTOP_MANAGER_FILE="$HOME/willyhorizont.github.io/.config/desktop-manager.sh"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/desktop-manager.sh" "$DESKTOP_MANAGER_FILE"

    # nemo Desktop Manager Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.nemo"
    dconf reset -f /org/nemo/
    dconf load /org/nemo/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/nemo/nemo.ini"
    gsettings set org.cinnamon.desktop.background picture-uri "file://$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg"
    gsettings set org.cinnamon.desktop.background picture-options "zoom"

    # spacefm Desktop Manager Config
    rm -rf ~/.config/spacefm/
    mkdir -p ~/.config/spacefm/
    "$HOME/willyhorizont.github.io/linux-debian-lxde/cp-and-replace-user-home.sh" ~/willyhorizont.github.io/linux-debian-lxde/.config/spacefm/session ~/.config/spacefm/session

    # pcmanfm Desktop Manager Config
    mkdir -p ~/.config/pcmanfm/default/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/pcmanfm/default/desktop-items-0.conf ~/.config/pcmanfm/default/desktop-items-0.conf
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/pcmanfm/default/pcmanfm.conf ~/.config/pcmanfm/default/pcmanfm.conf
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/libfm/dir-settings.conf ~/.config/libfm/dir-settings.conf
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/libfm/libfm.conf ~/.config/libfm/libfm.conf

    # xfdesktop4 Desktop Manager Config
    mkdir_xfce_config
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

    # caja Desktop Manager Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.mate\.caja"
    dconf reset -f /org/mate/caja/
    dconf load /org/mate/caja/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/caja/caja.ini"
    gsettings set org.mate.background picture-filename "$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg"
    gsettings set org.mate.background picture-options "zoom"
}
setup_desktop_manager_config

setup_bar_and_dock_config() {
    BAR_FILE="$HOME/willyhorizont.github.io/.config/bar.sh"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/bar.sh" "$BAR_FILE"

    # xfce-panel Bar and Dock Config
    mkdir_xfce_config
    cp -rf ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel/. ~/.config/xfce4/panel/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml
}
setup_bar_and_dock_config

setup_menu_config() {
    MENU_FILE="$HOME/willyhorizont.github.io/.config/menu.sh"
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/menu.sh" "$MENU_FILE"

    # xfce4-popup-whiskermenu xfce4-whiskermenu-plugin Menu Config
    # handled in xfce-panel Bar and Dock Config

    # rofi Menu Config
    # handled in ~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh

    # xfce4-appfinder Menu Config
    mkdir_xfce_config
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-appfinder.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-appfinder.xml
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel/launcher-31/rofi-windows-task-view-mac-mission-control.desktop ~/.config/xfce4/panel/launcher-31/rofi-windows-task-view-mac-mission-control.desktop
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel/launcher-32/run-launcher.desktop ~/.config/xfce4/panel/launcher-32/run-launcher.desktop
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/panel/launcher-61/xfce4-appfinder.desktop ~/.config/xfce4/panel/launcher-61/xfce4-appfinder.desktop
}
setup_menu_config

setup_run_launcher_config() {
    # rofi Run Launcher Config
    mkdir -p ~/.config/rofi/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/rofi/config.rasi ~/.config/rofi/config.rasi

    # synapse Run Launcher Config
    mkdir -p ~/.config/synapse/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/synapse/config.json ~/.config/synapse/config.json

    # kupfer Run Launcher Config
    mkdir -p ~/.config/kupfer/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/kupfer/kupfer.cfg ~/.config/kupfer/kupfer.cfg
}
setup_run_launcher_config

setup_web_browser_config() {
    # brave Web Browser Config
    # TODO

    # vivaldi Web Browser Config
    # TODO

    # firefox-esr Web Browser Config
    # TODO

    # epiphany-browser Web Browser Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.gnome\.Epiphany"
    dconf reset -f /org/gnome/epiphany/
    local CONF_FILE="$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/gnome/epiphany/epiphany.ini"
    dconf load /org/gnome/epiphany/ < "$CONF_FILE"
    if command -v flatpak >/dev/null 2>&1 && flatpak info org.gnome.Epiphany >/dev/null 2>&1; then
        local GS="flatpak run --command=gsettings org.gnome.Epiphany"
        local EPI="org.gnome.Epiphany"
        local EPI_WEB="org.gnome.Epiphany.web:/org/gnome/epiphany/web/"
        local EPI_UI="org.gnome.Epiphany.ui"
        $GS reset-recursively "$EPI" 2>/dev/null
        $GS reset-recursively "$EPI_WEB" 2>/dev/null
        $GS reset-recursively "$EPI_UI" 2>/dev/null
        safe_set_gsettings "$EPI" use-google-search-suggestions true
        safe_set_gsettings "$EPI" ask-for-default false
        safe_set_gsettings "$EPI" content-filters "['https://github.com/bnema/ublock-webkit-filters/releases/latest/download/combined-part1.json', 'https://github.com/bnema/ublock-webkit-filters/releases/latest/download/combined-part2.json']"
        safe_set_gsettings "$EPI" default-search-engine 'Google'
        safe_set_gsettings "$EPI" enable-caret-browsing false
        safe_set_gsettings "$EPI" homepage-url 'about:newtab'
        safe_set_gsettings "$EPI" incognito-search-engine 'Google'
        safe_set_gsettings "$EPI" new-windows-in-tabs true
        safe_set_gsettings "$EPI" restore-session-delaying-loads true
        safe_set_gsettings "$EPI" restore-session-policy 'always'
        safe_set_gsettings "$EPI" search-engine-providers "[{'url': <'https://duckduckgo.com/?q=%s&t=epiphany&kd=-1'>, 'bang': <'!ddg'>, 'name': <'DuckDuckGo'>}, {'url': <'https://www.google.com/search?q=%s'>, 'bang': <'!g'>, 'name': <'Google'>}]"
        safe_set_gsettings "$EPI" start-in-incognito-mode false
        safe_set_gsettings "$EPI" use-search-suggestions true
        safe_set_gsettings "$EPI" warn-on-close-unsubmitted-data true
        safe_set_gsettings "$EPI_UI" bottom-url-bar false
        safe_set_gsettings "$EPI_UI" expand-tabs-bar false
        safe_set_gsettings "$EPI_UI" keep-window-open false
        safe_set_gsettings "$EPI_UI" tabs-bar-visibility-policy 'always'
        safe_set_gsettings "$EPI_UI" webkit-features-page false
        safe_set_gsettings "$EPI_UI" webkit-features-page-show-internal false
        safe_set_gsettings "$EPI_WEB" always-show-full-url true
        safe_set_gsettings "$EPI_WEB" ask-on-download true
        safe_set_gsettings "$EPI_WEB" autofill-data false
        safe_set_gsettings "$EPI_WEB" default-zoom-level 1.0
        safe_set_gsettings "$EPI_WEB" enable-adblock true
        safe_set_gsettings "$EPI_WEB" enable-autosearch true
        safe_set_gsettings "$EPI_WEB" enable-cookie-banner false
        safe_set_gsettings "$EPI_WEB" enable-itp true
        safe_set_gsettings "$EPI_WEB" enable-mouse-gestures false
        safe_set_gsettings "$EPI_WEB" enable-navigation-gestures false
        safe_set_gsettings "$EPI_WEB" enable-popups false
        safe_set_gsettings "$EPI_WEB" enable-site-specific-quirks true
        safe_set_gsettings "$EPI_WEB" enable-spell-checking false
        safe_set_gsettings "$EPI_WEB" enable-user-css false
        safe_set_gsettings "$EPI_WEB" enable-user-js false
        safe_set_gsettings "$EPI_WEB" enable-webextensions false
        safe_set_gsettings "$EPI_WEB" enable-website-data-storage true
        safe_set_gsettings "$EPI_WEB" hardware-acceleration-policy 'always'
        safe_set_gsettings "$EPI_WEB" show-developer-actions true
        safe_set_gsettings "$EPI_WEB" switch-to-new-tab false
        safe_set_gsettings "$EPI_WEB" use-gnome-fonts true
    fi

    # chromium Web Browser Config
    # TODO

    if false; then
        true
    elif command -v brave >/dev/null 2>&1 || command -v brave-browser >/dev/null 2>&1 || command -v brave-browser-stable >/dev/null 2>&1; then
        xdg-settings set default-web-browser brave-browser.desktop
        sudo update-alternatives --set x-www-browser /usr/bin/brave-browser-stable 2>/dev/null || \
        sudo update-alternatives --set x-www-browser /usr/bin/brave-browser 2>/dev/null || \
        sudo update-alternatives --set x-www-browser /usr/bin/brave 2>/dev/null
        sudo update-alternatives --set gnome-www-browser /usr/bin/brave-browser-stable 2>/dev/null || \
        sudo update-alternatives --set gnome-www-browser /usr/bin/brave-browser 2>/dev/null || \
        sudo update-alternatives --set gnome-www-browser /usr/bin/brave 2>/dev/null
    elif command -v vivaldi >/dev/null 2>&1 || command -v vivaldi-stable >/dev/null 2>&1; then
        xdg-settings set default-web-browser vivaldi-stable.desktop
        sudo update-alternatives --set x-www-browser /usr/bin/vivaldi-stable 2>/dev/null || \
        sudo update-alternatives --set x-www-browser /usr/bin/vivaldi 2>/dev/null
        sudo update-alternatives --set gnome-www-browser /usr/bin/vivaldi-stable 2>/dev/null || \
        sudo update-alternatives --set gnome-www-browser /usr/bin/vivaldi 2>/dev/null
    elif command -v firefox >/dev/null 2>&1; then
        xdg-settings set default-web-browser firefox.desktop
        sudo update-alternatives --set x-www-browser /usr/bin/firefox
        sudo update-alternatives --set gnome-www-browser /usr/bin/firefox
    elif command -v firefox-esr >/dev/null 2>&1; then
        xdg-settings set default-web-browser firefox-esr.desktop
        sudo update-alternatives --set x-www-browser /usr/bin/firefox-esr
        sudo update-alternatives --set gnome-www-browser /usr/bin/firefox-esr
    elif command -v epiphany >/dev/null 2>&1 || command -v epiphany-browser >/dev/null 2>&1; then
        xdg-settings set default-web-browser org.gnome.Epiphany.desktop
        sudo update-alternatives --set x-www-browser /usr/bin/epiphany-browser 2>/dev/null || \
        sudo update-alternatives --set x-www-browser /usr/bin/epiphany 2>/dev/null
        sudo update-alternatives --set gnome-www-browser /usr/bin/epiphany-browser 2>/dev/null || \
        sudo update-alternatives --set gnome-www-browser /usr/bin/epiphany 2>/dev/null
    elif command -v chromium >/dev/null 2>&1; then
        xdg-settings set default-web-browser chromium.desktop
        sudo update-alternatives --set x-www-browser /usr/bin/chromium
        sudo update-alternatives --set gnome-www-browser /usr/bin/chromium
    fi
}
setup_web_browser_config

setup_archived_config() {
    # blackbox-terminal Terminal Emulator Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^com\.raggesilver\.BlackBox"
    dconf reset -f /com/raggesilver/BlackBox/
    dconf load /com/raggesilver/BlackBox/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/com/raggesilver/BlackBox/blackbox.ini"

    # terminator Terminal Emulator Config
    mkdir -p ~/.config/terminator/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/terminator/config ~/.config/terminator/config

    # gnome-console Terminal Emulator Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.gnome\.Console"
    dconf reset -f /org/gnome/Console/
    dconf load /org/gnome/Console/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/gnome/Console/console.ini"

    # lxterminal Terminal Emulator Config
    mkdir -p ~/.config/lxterminal/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/lxterminal/lxterminal.conf ~/.config/lxterminal/lxterminal.conf

    # gnome-terminal Terminal Emulator Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.gnome\.Terminal"
    dconf reset -f /org/gnome/terminal/
    dconf load /org/gnome/terminal/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/gnome/terminal/gnome-terminal.ini"

    # scite Text Editor Config
    cp "$HOME/willyhorizont.github.io/linux-debian-lxde/.SciTEUser.properties" "$HOME/.SciTEUser.properties"

    # pluma Text Editor Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.mate\.pluma"
    dconf reset -f /org/mate/pluma/
    dconf load /org/mate/pluma/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/pluma/pluma.ini"

    # mousepad Text Editor Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.xfce\.mousepad"
    dconf reset -f /org/xfce/mousepad/
    dconf load /org/xfce/mousepad/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/xfce/mousepad/mousepad.ini"

    # gnome-text-editor Text Editor Config
    [ "$VIEW_ALL_POSSIBLE_VALUE" = true ] && gsettings list-recursively | grep "^org\.gnome\.TextEditor"
    dconf reset -f /org/gnome/TextEditor/
    dconf load /org/gnome/TextEditor/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/gnome/TextEditor/gnome-text-editor.ini"

    # Version Control Config
    mkdir -p ~/.config/lazygit/
    cp ~/willyhorizont.github.io/linux-debian-lxde/.config/lazygit/config.yml ~/.config/lazygit/config.yml
}
setup_archived_config

"$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
