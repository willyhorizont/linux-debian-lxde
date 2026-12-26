#!/bin/bash

AUTO_YES=""

print_help() {
    echo "Format: minstall [-y|--yes] <package1> [package2 ...]"
}

while [[ "$1" == -* ]]; do
    case "$1" in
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
    print_help
    exit 1
fi

sudo apt install --no-install-recommends $AUTO_YES "$@"
[ -f "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" ] && "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
