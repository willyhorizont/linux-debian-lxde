#!/bin/bash

path_dir_files_to_drag="/tmp/files-to-drag"

FILES_TO_DRAG=(
    "$HOME/Codes/linux-debian-lxde/bt.sh"
    "$HOME/Codes/linux-debian-lxde/net.sh"
    "$HOME/Codes/linux-debian-lxde/cam.sh"
    "$HOME/Codes/linux-debian-lxde/mic.sh"
    "$HOME/Codes/linux-debian-lxde/vol.sh"
    "$HOME/Codes/linux-debian-lxde/powr-indctr.sh"
    "$HOME/Codes/linux-debian-lxde/idle-indctr.sh"
)

rm -rf "$path_dir_files_to_drag"
mkdir -p "$path_dir_files_to_drag"
cp -t "$path_dir_files_to_drag" "${FILES_TO_DRAG[@]}"

"$HOME/willyhorizont.github.io/linux-debian-lxde/open-dir.sh" --win thunar "$path_dir_files_to_drag"
