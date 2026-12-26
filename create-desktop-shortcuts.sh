#!/bin/bash

LOCAL_APPS_DIR="$HOME/.local/share/applications"
SYS_APPS_DIR="/usr/share/applications"
FLATPAK_APPS_DIR="/var/lib/flatpak/exports/share/applications"

sync_flatpak_exports() {
    mkdir -p "$LOCAL_APPS_DIR"
    cp "$FLATPAK_APPS_DIR"/*.desktop "$LOCAL_APPS_DIR"/ 2>/dev/null || true
}

cleanup_orphaned_shortcuts() {
    local f
    local exec_ln
    local cmd
    local app_id
    for f in "$LOCAL_APPS_DIR"/*.desktop; do
        [ -f "$f" ] || continue
        exec_ln=$(awk -F= '/^Exec=/ {sub(/^[^=]*=/, ""); print $0; exit}' "$f")
        cmd=$(printf '%s\n' "$exec_ln" | awk '{for(i=1;i<=NF;i++) if($i!="env" && $i !~ /=/) {gsub(/^["'\'']|["'\'']$/, "", $i); print $i; exit}}')
        if [ -n "$cmd" ]; then
            if ! command -v "$cmd" >/dev/null 2>&1; then
                rm -f "$f"
            elif [ "${cmd##*/}" = "flatpak" ]; then
                app_id=$(printf '%s\n' "$exec_ln" | awk '{
                    for(i=1; i<=NF; i++) {
                        if ($i == "run") {
                            for(j=i+1; j<=NF; j++) {
                                if ($j !~ /^-/) {
                                    gsub(/^["'\'']|["'\'']$/, "", $j)
                                    print $j
                                    exit
                                }
                            }
                        }
                    }
                }')
                if [ -n "$app_id" ] && ! flatpak info "$app_id" >/dev/null 2>&1; then
                    rm -f "$f"
                fi
            fi
        fi
    done
}

find_source_desktop() {
    local file_name="$1"
    if [ -f "$SYS_APPS_DIR/$file_name" ]; then
        printf '%s\n' "$SYS_APPS_DIR/$file_name"
    elif [ -f "$FLATPAK_APPS_DIR/$file_name" ]; then
        printf '%s\n' "$FLATPAK_APPS_DIR/$file_name"
    fi
}

set_desktop_key() {
    local target_file="$1"
    local key="$2"
    local value="$3"
    if grep -q "^${key}=" "$target_file"; then
        sed -i "s|^${key}=.*|${key}=${value}|" "$target_file"
    else
        sed -i "/^\[Desktop Entry\]/a ${key}=${value}" "$target_file"
    fi
}

hide_desktop_shortcut() {
    local app_name="$1"
    local file_name="${app_name}.desktop"
    local src_file
    local target_file="$LOCAL_APPS_DIR/$file_name"
    src_file=$(find_source_desktop "$file_name")
    if [ -n "$src_file" ]; then
        cp "$src_file" "$target_file" && {
            set_desktop_key "$target_file" "NoDisplay" "true"
            set_desktop_key "$target_file" "Hidden" "true"
        }
    fi
}

customize_desktop_shortcut() {
    local file_name="$1"
    local sed_args="$2"
    local src_file
    local target_file="$LOCAL_APPS_DIR/$file_name"
    src_file=$(find_source_desktop "$file_name")
    if [ -n "$src_file" ]; then
        cp "$src_file" "$target_file" && {
            sed -i "s|^NoDisplay=.*|NoDisplay=false|; s|^Hidden=.*|Hidden=false|; s|^OnlyShowIn=.*||g; ${sed_args}" "$target_file"
        }
    fi
}

LS_HIDDEN_APPS=(
    "display-im7.q16"
    "picom"
    "nemo-desktop"
    "org.gnome.DiskUtility"
    "gucharmap"
    "tkcvs"
    "io.github.mightycreak.Diffuse"
    "org.flameshot.Flameshot"
    "org.ksnip.ksnip"
    
    "libreoffice-startcenter"
    "libreoffice-math"
    "libreoffice-draw"
    "debian-xterm"
    "debian-uxterm"
    "rxvt-unicode"
    "xpenguins"
    
    # "pcmanfm"
    "spacefm"
    "rofi"
    "xfce4-appfinder"
    "xfce4-run"
    "kupfer"
    "synapse"
    
    "thunar-bulk-rename"
    "spacefm-find"
    
    "rofi-theme-selector"
    "pcmanfm-desktop-pref"
    "org.xfce.mousepad-settings"
    "xfce4-terminal-settings"
    "thunar-settings"
    "panel-preferences" # xfce4-panel
    "xfce-backdrop-settings"
    "lxhotkey-gtk"
    "lxinput"
    "lxrandr"
    "lxappearance"
    "lxsession-edit"
    "lxsession-default-apps"
    "obconf"
    
    "tint2conf"
    "tint2"
    "plank"
    
    "firefox-esr"
)

LS_CUSTOM_APPS=(
    'xfce4-terminal.desktop;                                                             s|^Name=.*|Name=Xfce Terminal Emulator|'
    'com.gexperts.Tilix.desktop;                                                         s|^Name=.*|Name=Tilix Terminal Emulator|'
    'Alacritty.desktop;                                                                  s|^Name=.*|Name=Alacritty Terminal Emulator|; s|^Icon=.*|Icon=utilities-terminal|'
    'kitty.desktop;                                                                      s|^Name=.*|Name=Kitty Terminal Emulator|'
    
    'com.raggesilver.BlackBox.desktop;                                                   s|^Name=.*|Name=Black Box Terminal Emulator|'
    'terminator.desktop;                                                                 s|^Name=.*|Name=Terminator Terminal Emulator|; s|^Icon=.*|Icon=utilities-terminal|'
    'org.gnome.Console.desktop;                                                          s|^Name=.*|Name=GNOME Console Terminal Emulator|'
    
    'thunar.desktop;                                                                     s|^Name=.*|Name=Thunar Xfce File Manager|'
    'nemo.desktop;                                                                       s|^Name=.*|Name=Nemo Cinnamon File Manager|'
    'pcmanfm.desktop;                                                                    s|^Name=.*|Name=PCMan LXDE File Manager|'
    'caja-browser.desktop;                                                               s|^Name=.*|Name=Caja MATE File Manager|'
    
    # Neovim
    'nvim.desktop;                                                                       s|^Name=.*|Name=Neovim Text Editor|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=x-terminal-emulator -e neovim %F|'
    # Vim
    'vim.desktop;                                                                        s|^Name=.*|Name=Vim Text Editor|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=x-terminal-emulator -e vim %F|'
    # Micro
    'micro.desktop;                                                                      s|^Name=.*|Name=Micro Text Editor|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=x-terminal-emulator -e micro %F|'
    # Geany (GNOME)
    'geany.desktop;                                                                      s|^Name=.*|Name=Geany GNOME Text Editor|'
    # Gedit (GNOME)
    'org.gnome.gedit.desktop;                                                            s|^Name=.*|Name=Gedit GNOME Text Editor|'
    # Fresh
    'fresh.desktop;                                                                      s|^Name=.*|Name=Fresh Text Editor|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=x-terminal-emulator -e fresh %F|'
    # CudaText
    'io.github.cudatext.CudaText-Qt.desktop;                                             s|^Name=.*|Name=CudaText Text Editor|'
    # NotepadNext
    'com.github.dail8859.NotepadNext.desktop;                                            s|^Name=.*|Name=NotepadNext Text Editor|'
    # Lite XL
    # TODO
    
    'com.microsoft.VSCode.desktop;                                                       s|^Name=.*|Name=Visual Studio Code Text Editor|'
    
    'com.obsproject.Studio.desktop;                                                      s|^Name=.*|Name=OBS Studio Screenrecorder|'
    
    'brave-browser.desktop;                                                              s|^Name=.*|Name=Brave Web Browser|'
    'vivaldi-stable.desktop;                                                             s|^Name=.*|Name=Vivaldi Web Browser|'
    # 'firefox-esr.desktop;                                                                s|^Name=.*|Name=Firefox Web Browser|'
    'firefox.desktop;                                                                    s|^Name=.*|Name=Firefox Web Browser|'
    'org.gnome.Epiphany.desktop;                                                         s|^Name=.*|Name=Epiphany GNOME Web Browser|'
    'chromium.desktop;                                                                   s|^Name=.*|Name=Chromium Web Browser|'
    
    'gpicview.desktop;                                                                   s|^Name=.*|Name=GPicView Image Viewer|'
    'lxmusic.desktop;                                                                    s|^Name=.*|Name=LXMusic LXDE Audio Player|'
    'mpv.desktop;                                                                        s|^Name=.*|Name=mpv Video Player|'
    
    'transmission-gtk.desktop;                                                           s|^Name=.*|Name=Transmission Torrent Download Manager|'
    
    'galculator.desktop;                                                                 s|^Name=.*|Name=Galculator Calculator|'
    'libreoffice-writer.desktop;                                                         s|^Name=.*|Name=LibreOffice Writer Microsoft Word Editor|'
    'libreoffice-calc.desktop;                                                           s|^Name=.*|Name=LibreOffice Calc Microsoft Excel Editor|'
    'libreoffice-impress.desktop;                                                        s|^Name=.*|Name=LibreOffice Impress Microsoft PowerPoint Editor|'
    
    'xarchiver.desktop;                                                                  s|^Name=.*|Name=Xarchiver Archive Manager|'
    
    'lxtask.desktop;                                                                     s|^Name=.*|Name=LXTask LXDE Task Manager|'
    'btop.desktop;                                                                       s|^Name=.*|Name=BTOP++ Task Manager|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=x-terminal-emulator -e btop|'
    # 'htop.desktop;                                                                       s|^Name=.*|Name=htop Task Manager|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=x-terminal-emulator -e htop|'
    
    'cmatrix.desktop;                                                                    s|^Name=.*|Name=cmatrix|; s|^Terminal=.*|Terminal=false|; s|^Exec=.*|Exec=xterm -xrm "XTerm*color2: #008000" -xrm "XTerm*color7: #FFFFFF" -e cmatrix -a|'
    
    # 'lxappearance.desktop;                                                               s|^Name=.*|Name=LXAppearance LXDE Control Panel|'
    # 'obconf.desktop;                                                                     s|^Name=.*|Name=obconf Openbox Control Panel|'
    # 'org.gnome.DiskUtility.desktop;                                                      s|^Name=.*|Name=GNOME Disk Partition Manager|'
    # 'rxvt-unicode.desktop;                                                               s|^Name=.*|Name=URxvt|; s|^Icon=.*|Icon=utilities-terminal|'
    
    # 'org.inkscape.Inkscape.desktop;                                                      s|^Name=.*|Name=Inkscape|'
    # 'com.obsproject.Studio.desktop;                                                      s|^Name=.*|Name=OBS Studio|'
)

sync_flatpak_exports
cleanup_orphaned_shortcuts

for app_name in "${LS_HIDDEN_APPS[@]}"; do
    hide_desktop_shortcut "$app_name"
done

for kv in "${LS_CUSTOM_APPS[@]}"; do
    file_name="${kv%%;*}"
    raw_sed="${kv#*;}"
    sed_args="${raw_sed#"${raw_sed%%[![:space:]]*}"}"
    customize_desktop_shortcut "$file_name" "$sed_args"
done

update-desktop-database "$LOCAL_APPS_DIR" && sudo update-desktop-database "$SYS_APPS_DIR"
"$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-apps-provider.sh" --clear-cache >/dev/null 2>&1
