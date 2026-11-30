#!/bin/sh

mkdir -p ~/.local/share/applications/

cat << EOF > ~/.local/share/applications/exit.desktop
[Desktop Entry]
Name=Exit
Comment=Exit
Exec=sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh"
Terminal=false
Type=Application
Icon=system-shutdown
Categories=System;Utility;Settings;
OnlyShowIn=LXDE;openbox;i3;
EOF

cat << EOF > ~/.local/share/applications/lock.desktop
[Desktop Entry]
Name=Lock
Comment=Lock
Exec=sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh --lock"
Terminal=false
Type=Application
Icon=system-lock-screen
Categories=System;Utility;Settings;
OnlyShowIn=LXDE;openbox;i3;
EOF

cat << EOF > ~/.local/share/applications/logout.desktop
[Desktop Entry]
Name=Logout
Comment=Logout
Exec=sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh --logout"
Terminal=false
Type=Application
Icon=system-log-out
Categories=System;Utility;Settings;
OnlyShowIn=LXDE;openbox;i3;
EOF

cat << EOF > ~/.local/share/applications/suspend.desktop
[Desktop Entry]
Name=Suspend
Comment=suspend
Exec=sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh --suspend"
Terminal=false
Type=Application
Icon=system-suspend
Categories=System;Utility;Settings;
Keywords=sleep;
OnlyShowIn=LXDE;openbox;i3;
EOF

cat << EOF > ~/.local/share/applications/reboot.desktop
[Desktop Entry]
Name=Reboot
Comment=reboot
Exec=sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh --reboot"
Terminal=false
Type=Application
Icon=system-reboot
Categories=System;Utility;Settings;
Keywords=restart;
OnlyShowIn=LXDE;openbox;i3;
EOF

cat << EOF > ~/.local/share/applications/shutdown.desktop
[Desktop Entry]
Name=Shutdown
Comment=shutdown
Exec=sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh --shutdown"
Terminal=false
Type=Application
Icon=system-shutdown
Categories=System;Utility;Settings;
Keywords=poweroff;
OnlyShowIn=LXDE;openbox;i3;
EOF

for APP_NAME in \
    "display-im7.q16" \
    "libreoffice-startcenter" \
    "libreoffice-math" \
    "libreoffice-draw" \
    "rofi-theme-selector" \
    "rofi" \
    "vim" \
    "tilda-dbus" \
; do
    if [ -f "/usr/share/applications/$APP_NAME.desktop" ]; then
        cp "/usr/share/applications/$APP_NAME.desktop" ~/.local/share/applications/ && {
            if grep -q "^NoDisplay=" "$HOME/.local/share/applications/$APP_NAME.desktop"; then
                sed -i 's/^NoDisplay=.*/NoDisplay=true/' "$HOME/.local/share/applications/$APP_NAME.desktop"
            else
                sed -i '/^\[Desktop Entry\]/a NoDisplay=true' "$HOME/.local/share/applications/$APP_NAME.desktop"
            fi
        }
    fi
done

modify_desktop_shorcuts() {
    local file_name="$1"
    local sed_script="$2"
    if [ -f "/usr/share/applications/$file_name" ]; then
        cp "/usr/share/applications/$file_name" ~/.local/share/applications/ && {
            sed -i "$sed_script" "$HOME/.local/share/applications/$file_name"
        }
    fi
}

for KV in \
    'xfce4-terminal.desktop;        s|^Name=.*|Name=Xfce Terminal Emulator|' \
    'thunar.desktop;                s|^Name=.*|Name=Thunar Xfce File Manager|' \
    'firefox-esr.desktop;           s|^Name=.*|Name=Firefox Web Browser|' \
    'org.gnome.Epiphany.desktop;    s|^Name=.*|Name=Epiphany GNOME Web Browser|' \
    'chromium.desktop;              s|^Name=.*|Name=Chromium Web Browser|' \
    'pluma.desktop;                 s|^Name=.*|Name=Pluma MATE Text Editor|' \
    'org.gnome.TextEditor.desktop;  s|^Name=.*|Name=GNOME Text Editor|' \
    'org.gnome.Terminal.desktop;    s|^Name=.*|Name=GNOME Terminal|' \
    'caja-browser.desktop;          s|^NoDisplay=.*|NoDisplay=false|; s|^OnlyShowIn=.*||g' \
    'rxvt-unicode.desktop;          s|^Icon=.*|Icon=utilities-terminal|; s|^Name=.*|Name=URxvt|' \
    'Alacritty.desktop;             s|^Icon=.*|Icon=utilities-terminal|' \
    'btop.desktop;                  s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=xfce4-terminal -e btop|' \
    'cmatrix.desktop;               s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=xterm -xrm "XTerm*color2: #008000" -xrm "XTerm*color7: #FFFFFF" -e cmatrix -a|' \
    'fresh.desktop;                 s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=xfce4-terminal -e fresh %F|' \
; do
    FILE_NAME="${KV%%;*}"
    RAW_SED="${KV#*;}"
    SED_ARGS="${RAW_SED#"${RAW_SED%%[![:space:]]*}"}"
    modify_desktop_shorcuts "$FILE_NAME" "$SED_ARGS"
done

update-desktop-database ~/.local/share/applications && sudo update-desktop-database /usr/share/applications

"$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-apps-provider.sh" --clear-cache >/dev/null 2>&1
