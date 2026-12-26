#!/bin/bash

SIMULATE=0
AUTO_YES=""

print_help() {
    echo "Format: purgex [-s|--simulate] [-y|--yes] <package1> [package2 ...]"
}

while [[ "$1" == -* ]]; do
    case "$1" in
        -s|--simulate)
            SIMULATE=1
            shift
            ;;
        -y|--yes)
            AUTO_YES="-y"
            shift
            ;;
        *)
            echo "Error: Unknown option '$1'"
            print_help
            exit 1
            ;;
    esac
done

if [ -z "$1" ]; then
    echo "Error: No packages specified!"
    print_help
    exit 1
fi

INSTALLED_PKGS=()
for pkg in "$@"; do
    if dpkg-query -W -f='${Status}\n' "$pkg" 2>/dev/null | grep -qE "install ok installed|deinstall ok config-files"; then
        INSTALLED_PKGS+=("$pkg")
    fi
done

if [ "${#INSTALLED_PKGS[@]}" -eq 0 ]; then
    exit 0
fi

if [ "$SIMULATE" -eq 1 ]; then
    apt purge --simulate "${INSTALLED_PKGS[@]}" && apt autoremove --purge --simulate
    for pkg in "${INSTALLED_PKGS[@]}"; do
        echo "[ $pkg ]"
        apt-cache rdepends --installed "$pkg"
    done
else
    sudo apt purge $AUTO_YES "${INSTALLED_PKGS[@]}" && sudo apt autoremove --purge $AUTO_YES
    [ -f "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" ] && "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
fi
