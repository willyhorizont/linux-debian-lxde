# \[\e[1;96m\]\u = user #CCFF00 (Slot 11).
# \[\e[1;94m\]@ = @ #00ADD8 (Slot 9).
# \[\e[1;95m\]\h = hostname #FF1493 (Slot 10).
# \[\e[1;94m\]@ = @ #00ADD8 (Slot 9).
# \[\e[1;96m\][\$PROMPT_TIME] = [timestamp] #CCFF00 (Slot 11).
# \[\e[1;94m\]: = : #00ADD8 (Slot 9).
# \[\e[1;95m\]\w/ = dir #FF1493 (Slot 10) + Suffix /.
# \n\[\e[1;94m\]\$ atau \# = Newline and $ or # #00ADD8 (Slot 9).
# \[\e[0m\]  = last space and command #CCFF00 (Reset to default).

PROMPT_COMMAND='PROMPT_TIME=$(date "+%a-%d-%b-%Y|%I:%M:%S%p")'
PS1="\[\e[1;96m\]\u\[\e[1;94m\]@\[\e[1;95m\]\h\[\e[1;94m\]@\[\e[1;96m\][\$PROMPT_TIME]\[\e[1;94m\]:\[\e[1;95m\]\w/\[\e[0m\]\n\[\e[1;94m\]\$\[\e[0m\] "

alias upgrayedd='sudo apt update && sudo apt upgrade -y && sudo apt autoremove --purge'
minstall() {
    if [ -z "$1" ]; then
        echo "Format: minstall <package1> [package2 ...]"
        return 1
    fi
    sudo apt install --no-install-recommends "$@"
    [ -f "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" ] && "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
}
purgex() {
    if [ -z "$1" ]; then
        echo "Format: purgex [-s|--simulate] <package1> [package2 ...]  or  purgex <package1> [package2 ...]"
        return 1
    fi
    case "$1" in
        -s|--simulate)
            if [ -z "$2" ]; then
                echo "Error: Invalid arguments!"
                echo "Format: purgex [-s|--simulate] <package1> [package2 ...]"
                return 1
            fi
            shift
            apt purge --simulate "$@" && apt autoremove --purge --simulate
            for pkg in "$@"; do
                echo "[ $pkg ]"
                apt-cache rdepends --installed "$pkg"
            done
            ;;
        *)
            sudo apt purge "$@" && sudo apt autoremove --purge
            [ -f "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" ] && "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
            ;;
    esac
}
flatinst() {
    if ! command -v flatpak >/dev/null 2>&1; then
        echo "Error: flatpak is not installed."
        return 1
    fi
    if [ -z "$1" ]; then
        echo "Format: flatinst <app_id1> [app_id2 ...]"
        return 1
    fi
    flatpak install --or-update flathub "$@"
    [ -f "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" ] && "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
}
flatuninst() {
    if ! command -v flatpak >/dev/null 2>&1; then
        echo "Error: flatpak is not installed."
        return 1
    fi
    if [ -z "$1" ]; then
        echo "Format: flatuninst <app_id1> [app_id2 ...]"
        return 1
    fi
    flatpak uninstall --delete-data "$@" && flatpak uninstall --unused
    [ -f "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" ] && "$HOME/willyhorizont.github.io/linux-debian-lxde/create-desktop-shortcuts.sh" >/dev/null 2>&1
}
alias xlrun='$HOME/willyhorizont.github.io/cross-language-programming-concepts/xlrun.sh'
alias musicsv='export PYTHONDONTWRITEBYTECODE=1; $HOME/willyhorizont.github.io/musicsv-player/runner.sh $HOME/willyhorizont.github.io/musicsv-player/musicsv-player.sh'

export ALACRITTY_SOCKET_DIR="/tmp"
export WAYLAND_DISPLAY=""
export FZF_DEFAULT_OPTS_FILE=~/.fzfrc

source /usr/share/doc/fzf/examples/key-bindings.bash
source /usr/share/doc/fzf/examples/completion.bash
