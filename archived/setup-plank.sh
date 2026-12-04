#!/bin/bash

dump_config() {
    mkdir -p "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/net/launchpad/plank/"
    dconf dump /net/launchpad/plank/ > "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/net/launchpad/plank/plank.ini"
}

setup_manual() {
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ alignment 'center'
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ auto-pinning true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ current-workspace-only false
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ dock-items "['xfce4-terminal.dockitem', 'caja-browser.dockitem', 'firefox-esr.dockitem', 'org.gnome.Epiphany.dockitem', 'chromium.dockitem', 'pluma.dockitem']"
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ hide-delay 0
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ hide-mode 'none'
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ icon-size 36
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ items-alignment 'center'
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ lock-items false
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ monitor ''
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ offset -94
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ pinned-only false
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ position 'bottom'
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ pressure-reveal false
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ show-dock-item false
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ theme 'windows-7-or-10-style'
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ tooltips-enabled true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ unhide-delay 0
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ zoom-enabled false
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ zoom-percent 150
    gsettings set net.launchpad.plank enabled-docks "['dock1']"
}

reset_config() {
    dconf reset -f /net/launchpad/plank/
}

grep_schema() {
    grep -rn 'id="net.launchpad.plank' /usr/share/glib-2.0/schemas/
}

info() {
    gsettings list-recursively | grep "^net\.launchpad\.plank"
    gsettings list-recursively net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/
    dconf dump /net/launchpad/plank/
}

reset_config
# grep_schema
# info

dconf load /net/launchpad/plank/ < "$HOME/willyhorizont.github.io/linux-debian-lxde/dconf/net/launchpad/plank/plank.ini"

# info
