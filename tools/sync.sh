#!/bin/bash

rm -rf "$HOME/willyhorizont.github.io/linux-debian-lxde/"
mkdir -p "$HOME/willyhorizont.github.io/linux-debian-lxde/"
cp -r "$HOME/Codes/linux-debian-lxde/." "$HOME/willyhorizont.github.io/linux-debian-lxde/"

"$HOME/willyhorizont.github.io/linux-debian-lxde/reset.sh" --sync-wm-config-only >/dev/null 2>&1
