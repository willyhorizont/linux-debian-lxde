#!/bin/bash

systemctl list-units --state=running,listening > "$HOME/Codes/linux-debian-lxde/units.txt"
systemctl list-units --state=running,listening --user > "$HOME/Codes/linux-debian-lxde/units-user.txt"
systemctl list-unit-files --state=enabled,disabled,masked > "$HOME/Codes/linux-debian-lxde/unit-files.txt"
systemctl list-unit-files --user --state=enabled,disabled,masked > "$HOME/Codes/linux-debian-lxde/unit-files-user.txt"
dpkg -l > "$HOME/Codes/linux-debian-lxde/dpkg-l.txt"
command -v flatpak >/dev/null 2>&1 && {
    script -q -e -c "stty cols 2000; flatpak list --all --columns=all" /dev/null | tr -d '\r' | awk '
        NR == 1 {
            gsub(/\x1b\[[0-9;]*m/, "")
            sub(/[[:space:]]+$/, "")
            gsub(/[[:space:]]{2,}/, "\t")
            print
            exit
        }
    '
    flatpak list --all --columns=all
} | awk -F'\t' '
{
    for (i = 1; i <= NF; i++) {
        row[NR, i] = $i
        if (length($i) > max[i]) max[i] = length($i)
    }
    if (NF > max_nf) max_nf = NF
}
END {
    for (r = 1; r <= NR; r++) {
        line = ""
        for (c = 1; c <= max_nf; c++) {
            line = line sprintf("%-*s  ", max[c], row[r, c])
        }
        sub(/[[:space:]]+$/, "", line)
        print line
    }
}' > "$HOME/Codes/linux-debian-lxde/flatpak-list.txt"
