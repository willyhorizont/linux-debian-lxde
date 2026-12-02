#!/bin/bash

# mate|caja

# unset
# gsettings set org.mate.background picture-filename "'$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg'"
# gsettings set org.mate.background picture-options "'zoom'"
# gio set -t string "$HOME/Desktop" metadata::folder-background-image "file://$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg"
# gio set -t string "$HOME/Desktop" metadata::caja-icon-view-auto-layout "false"
# gio set -t string "$HOME/Desktop" metadata::caja-icon-view-lock-icons-position "false"
# gio set -t string "$HOME/Desktop" metadata::caja-icon-view-tighter-layout "true"

# dconf write /org/mate/caja/icon-view/default-use-tighter-layout false
# dconf write /org/mate/caja/list-view/default-column-order "['name', 'size', 'type', 'date_modified', 'date_accessed', 'date_created', 'extension', 'group', 'where', 'mime_type', 'octal_permissions', 'owner', 'permissions', 'selinux_context', 'size_on_disk']"
# dconf write /org/mate/caja/list-view/default-visible-columns "['name', 'size', 'type', 'date_modified']"
# dconf write /org/mate/caja/preferences/background-color "''"
# dconf write /org/mate/caja/preferences/background-set false
# dconf write /org/mate/caja/preferences/background-uri "'file://$HOME/willyhorizont.github.io/linux-debian-lxde/wallpapers/pexels-arina-dmitrieva-66352626-11066411-1.jpg'"

# reset
gsettings reset org.mate.background picture-filename
gsettings reset org.mate.background picture-options

gio set -d "$HOME/Desktop" metadata::folder-background-image
gio set -d "$HOME/Desktop" metadata::caja-icon-view-auto-layout
gio set -d "$HOME/Desktop" metadata::caja-icon-view-lock-icons-position
gio set -d "$HOME/Desktop" metadata::caja-icon-view-tighter-layout

dconf reset /org/mate/caja/icon-view/default-use-tighter-layout
dconf reset /org/mate/caja/list-view/default-column-order
dconf reset /org/mate/caja/list-view/default-visible-columns
dconf reset /org/mate/caja/preferences/background-color
dconf reset /org/mate/caja/preferences/background-set
dconf reset /org/mate/caja/preferences/background-uri

dconf reset -f /org/mate/caja/list-view/
dconf reset -f /org/mate/caja/icon-view/

# dconf reset -f /org/mate/
