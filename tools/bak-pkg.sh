#!/bin/bash

systemctl list-units --state=running,listening > "$HOME/Codes/linux-debian-lxde/units.txt"
systemctl list-units --state=running,listening --user > "$HOME/Codes/linux-debian-lxde/units-user.txt"
systemctl list-unit-files --state=enabled,disabled,masked > "$HOME/Codes/linux-debian-lxde/unit-files.txt"
systemctl list-unit-files --user --state=enabled,disabled,masked > "$HOME/Codes/linux-debian-lxde/unit-files-user.txt"
dpkg -l > "$HOME/Codes/linux-debian-lxde/dpkg-l.txt"
