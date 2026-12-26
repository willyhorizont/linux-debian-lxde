#!/bin/bash

if ! command -v flatpak >/dev/null 2>&1; then
    echo "Error: flatpak is not installed."
    exit 1
fi

AUTO_FLAGS=""

print_help() {
    echo "Format: flatuninst [-y|--yes] <app_id1> [app_id2 ...]"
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

INSTALLED_APPS=()
for app in "$@"; do
    if flatpak info "$app" >/dev/null 2>&1; then
        INSTALLED_APPS+=("$app")
    fi
done

if [ "${#INSTALLED_APPS[@]}" -eq 0 ]; then
    exit 0
fi

flatpak uninstall --delete-data $AUTO_FLAGS "${INSTALLED_APPS[@]}" && flatpak uninstall --unused $AUTO_FLAGS
[ -f "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" ] && "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
