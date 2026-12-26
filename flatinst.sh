#!/bin/bash

if ! command -v flatpak >/dev/null 2>&1; then
    echo "Error: flatpak is not installed."
    exit 1
fi

AUTO_FLAGS=""

print_help() {
    echo "Format: flatinst [-y|--yes] <app_id1> [app_id2 ...]"
}

while [[ "$1" == -* ]]; do
    case "$1" in
        -y|--yes)
            AUTO_FLAGS="-y --noninteractive"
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

flatpak install --or-update $AUTO_FLAGS flathub "$@"
[ -f "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" ] && "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
