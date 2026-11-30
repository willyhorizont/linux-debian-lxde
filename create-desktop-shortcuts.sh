#!/bin/bash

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

LS_APP_NAME=(
    "display-im7.q16"
    "libreoffice-startcenter"
    "libreoffice-math"
    "libreoffice-draw"
    "rofi-theme-selector"
    "rofi"
    "xfce4-appfinder"
    "vim"
    "micro"
    "tilda-dbus"
    "org.xfce.mousepad-settings"
    "xfce4-terminal-settings"
    "thunar-settings"
    "thunar-bulk-rename"
    "tint2conf"
    "lxhotkey-gtk" # todo
    "lxinput" # todo
    "lxrandr" # todo
    "lxappearance" # todo
    "lxsession-edit" # todo
    "lxsession-default-apps" # todo
    "obconf" # todo
    "org.gnome.DiskUtility" # todo
    "gucharmap" # todo
    "xpenguins"
    "tint2"
    "plank"
    "picom"
    "debian-xterm"
    "debian-uxterm"
    "rxvt-unicode"
)

for APP_NAME in "${LS_APP_NAME[@]}"; do
    if [ -f "/usr/share/applications/$APP_NAME.desktop" ]; then
        cp "/usr/share/applications/$APP_NAME.desktop" "$HOME/.local/share/applications/" && {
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
            sed -i "s|^NoDisplay=.*|NoDisplay=false|; s|^OnlyShowIn=.*||g; ${sed_script}" "$HOME/.local/share/applications/$file_name"
        }
    fi
}

LS_KV=(
    'xfce4-terminal.desktop;             s|^Name=.*|Name=Xfce Terminal Emulator|'
    'org.gnome.Terminal.desktop;         s|^Name=.*|Name=GNOME Terminal Emulator|'
    'com.gexperts.Tilix.desktop;         s|^Name=.*|Name=Tilix Terminal Emulator|'
    'Alacritty.desktop;                  s|^Name=.*|Name=Alacritty Terminal Emulator|; s|^Icon=.*|Icon=utilities-terminal|'
    'kitty.desktop;                      s|^Name=.*|Name=Kitty Terminal Emulator|'
    'tilda.desktop;                      s|^Name=.*|Name=Tilda Terminal Emulator|'
    'thunar.desktop;                     s|^Name=.*|Name=Thunar Xfce File Manager|'
    'caja-browser.desktop;               s|^Name=.*|Name=Caja MATE File Manager|'
    'pluma.desktop;                      s|^Name=.*|Name=Pluma MATE Text Editor|'
    'org.gnome.gedit.desktop;            s|^Name=.*|Name=Gedit GNOME Text Editor|'
    'geany.desktop;                      s|^Name=.*|Name=Geany GNOME Text Editor|'
    'org.xfce.mousepad.desktop;          s|^Name=.*|Name=Mousepad Xfce Text Editor|'
    'org.gnome.TextEditor.desktop;       s|^Name=.*|Name=GNOME Text Editor|'
    'com.microsoft.VSCode.desktop;       s|^Name=.*|Name=Visual Studio Code Text Editor|'
    'fresh.desktop;                      s|^Name=.*|Name=Fresh TUI Text Editor|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=xfce4-terminal -e fresh %F|'
    'firefox-esr.desktop;                s|^Name=.*|Name=Firefox Web Browser|'
    'org.gnome.Epiphany.desktop;         s|^Name=.*|Name=Epiphany GNOME Web Browser|'
    'chromium.desktop;                   s|^Name=.*|Name=Chromium Web Browser|'
    'brave-browser.desktop;              s|^Name=.*|Name=Brave Web Browser|'
    'vivaldi-stable.desktop;             s|^Name=.*|Name=Vivaldi Web Browser|'
    'gpicview.desktop;                   s|^Name=.*|Name=GPicView Image Viewer|'
    'lxmusic.desktop;                    s|^Name=.*|Name=LXMusic LXDE Audio Player|'
    'mpv.desktop;                        s|^Name=.*|Name=mpv Video Player|'
    'transmission-gtk.desktop;           s|^Name=.*|Name=Transmission Torrent Download Manager|'
    'galculator.desktop;                 s|^Name=.*|Name=Galculator Calculator|'
    'libreoffice-writer.desktop;         s|^Name=.*|Name=LibreOffice Writer Microsoft Word Editor|'
    'libreoffice-calc.desktop;           s|^Name=.*|Name=LibreOffice Calc Microsoft Excel Editor|'
    'libreoffice-impress.desktop;        s|^Name=.*|Name=LibreOffice Impress Microsoft PowerPoint Editor|'
    'xarchiver.desktop;                  s|^Name=.*|Name=Xarchiver Archive Manager|'
    # 'lxappearance.desktop;               s|^Name=.*|Name=LXAppearance LXDE Control Panel|'
    # 'obconf.desktop;                     s|^Name=.*|Name=obconf Openbox Control Panel|'
    # 'org.gnome.DiskUtility.desktop;      s|^Name=.*|Name=GNOME Disk Partition Manager|'
    'lxtask.desktop;                     s|^Name=.*|Name=LXTask LXDE Task Manager|'
    'btop.desktop;                       s|^Name=.*|Name=btop Task Manager|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=xfce4-terminal -e btop|'
    'htop.desktop;                       s|^Name=.*|Name=htop Task Manager|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=xfce4-terminal -e htop|'
    'cmatrix.desktop;                    s|^Name=.*|Name=cmatrix|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=xterm -xrm "XTerm*color2: #008000" -xrm "XTerm*color7: #FFFFFF" -e cmatrix -a|'
    # 'rxvt-unicode.desktop;          s|^Icon=.*|Icon=utilities-terminal|; s|^Name=.*|Name=URxvt|'
)

for KV in "${LS_KV[@]}"; do
    FILE_NAME="${KV%%;*}"
    RAW_SED="${KV#*;}"
    SED_ARGS="${RAW_SED#"${RAW_SED%%[![:space:]]*}"}"
    modify_desktop_shorcuts "$FILE_NAME" "$SED_ARGS"
done

update-desktop-database ~/.local/share/applications && sudo update-desktop-database /usr/share/applications

"$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-apps-provider.sh" --clear-cache >/dev/null 2>&1
