#!/bin/sh

"$HOME/.config/start-desktop.sh" --kill >/dev/null 2>&1
"$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-manage-apps.sh" --clear-cache >/dev/null 2>&1
find ~/.config/xfce4/ -type f -delete 2>/dev/null
mkdir -p ~/.config/xfce4/
cp -rf ~/willyhorizont.github.io/linux-debian-lxde/.config/xfce4/* ~/.config/xfce4/
mkdir -p ~/.local/share/plank/themes/windows-7-or-10-style/
cp ~/willyhorizont.github.io/linux-debian-lxde/.local/share/plank/themes/windows-7-or-10-style/dock.theme ~/.local/share/plank/themes/windows-7-or-10-style/dock.theme
cp ~/willyhorizont.github.io/linux-debian-lxde/.fzfrc ~/.fzfrc
mkdir -p ~/willyhorizont.github.io/.config/
cp ~/willyhorizont.github.io/linux-debian-lxde/.windowignore ~/willyhorizont.github.io/.config/.windowignore
mkdir -p ~/willyhorizont.github.io/.config/i3/
cp ~/willyhorizont.github.io/linux-debian-lxde/i3/.windowignore ~/willyhorizont.github.io/.config/i3/.windowignore
mkdir -p ~/.config/fresh/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/fresh/config.json ~/.config/fresh/config.json
mkdir -p ~/.config/gtk-3.0/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/gtk-3.0/gtk.css ~/.config/gtk-3.0/gtk.css
mkdir -p ~/.config/lazygit/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/lazygit/config.yml ~/.config/lazygit/config.yml
mkdir -p ~/.config/btop/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/btop/btop.conf ~/.config/btop/btop.conf
mkdir -p ~/.config/alacritty/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/alacritty/alacritty.toml ~/.config/alacritty/alacritty.toml
mkdir -p ~/.config/lxterminal/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/lxterminal/lxterminal.conf ~/.config/lxterminal/lxterminal.conf
mkdir -p ~/.config/dunst/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/dunst/dunstrc ~/.config/dunst/dunstrc
mkdir -p ~/.config/rofi/
cp ~/willyhorizont.github.io/linux-debian-lxde/.config/rofi/config.rasi ~/.config/rofi/config.rasi
mkdir -p ~/.themes/XL/
cp -r ~/willyhorizont.github.io/linux-debian-lxde/.themes/XL/* ~/.themes/XL/
mkdir -p ~/.config/polybar/
cp -r ~/willyhorizont.github.io/linux-debian-lxde/.config/polybar/* ~/.config/polybar/
cp ~/willyhorizont.github.io/linux-debian-lxde/.Xresources ~/.Xresources
xrdb -merge ~/.Xresources
CMD_SET_CUR_DESKTOP='sh -c "$HOME/willyhorizont.github.io/linux-debian-lxde/set-env.sh"'
grep -qxF "$CMD_SET_CUR_DESKTOP" ~/.profile || echo "$CMD_SET_CUR_DESKTOP" >> ~/.profile
# update-desktop-database ~/.local/share/applications && sudo update-desktop-database /usr/share/applications

xdg-mime default thunar.desktop inode/directory
"$HOME/willyhorizont.github.io/linux-debian-lxde/style-selector.sh" --default >/dev/null 2>&1
