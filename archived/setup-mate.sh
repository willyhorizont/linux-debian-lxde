#!/bin/bash

grep_metadata() {
    local p="$1"
    [ -z "$p" ] && p="$HOME/Desktop"
    gio info "$p" | grep metadata::
}

dump_config() {
    mkdir -p "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/"
    dconf dump /org/mate/ > "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/mate.ini"
}

setup_manual() {
    gsettings set org.mate.background show-desktop-icons false
    gsettings set org.mate.media-handling autorun-never true
    gsettings set org.mate.media-handling automount-open false
    gsettings set org.mate.caja.preferences always-use-browser true
    gsettings set org.mate.caja.preferences show-hidden-files true
    gsettings set org.mate.caja.preferences default-folder-viewer 'icon-view'
    gsettings set org.mate.caja.preferences click-policy 'double'
    gsettings set org.mate.caja.preferences executable-text-activation 'ask'
    gsettings set org.mate.caja.preferences confirm-trash true
    gsettings set org.mate.caja.preferences confirm-move-to-trash false
    gsettings set org.mate.caja.preferences enable-delete false
    gsettings set org.mate.caja.preferences show-backup-files false
    gsettings set org.mate.caja.window-state start-with-toolbar true
    gsettings set org.mate.caja.window-state start-with-sidebar true
    gsettings set org.mate.caja.window-state start-with-location-bar true
    gsettings set org.mate.caja.window-state start-with-status-bar true
    gsettings set org.mate.caja.desktop home-icon-visible false
    gsettings set org.mate.caja.desktop trash-icon-visible false
    gsettings set org.mate.caja.desktop computer-icon-visible false
}

reset_config() {
    dconf reset -f /org/mate/
}

grep_schema() {
    grep -rn "path=\"/org/mate/" /usr/share/glib-2.0/schemas/
}

info() {
    gsettings list-recursively | grep "^org\.mate\."
    dconf dump /org/mate/
}

reset_config
# grep_schema
# info

dconf load /org/mate/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/org/mate/mate.ini"

# info
