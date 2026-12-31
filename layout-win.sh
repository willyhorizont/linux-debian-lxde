#!/bin/bash

SCRIPT_NAME="layout-win.sh"

case "$DESKTOP_SESSION" in
    i3|awesome|qtile|notion)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/append-log-msg.sh" "[$SCRIPT_NAME] Unsupported DESKTOP_SESSION: [$DESKTOP_SESSION]"
        exit 1
        ;;
esac

case "$DESKTOP_SESSION" in
    *)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool || exit 1
        ;;
esac

TITLE_BAR_H=24
BORDER_W=1
GAP=0
STATE_FILE="/tmp/ewmh-win-layout.state"
FLOAT_STATE_FILE="/tmp/ewmh-manual-float.state"
TILE_STATE_FILE="/tmp/ewmh-manual-tile.state"
LAYOUTS=(
    "master-stack"
    "dwindle"
    "spiral"
)

get_cur_layout() {
    if [ -f "$STATE_FILE" ]; then
        local val
        val=$(cat "$STATE_FILE" 2>/dev/null)
        for l in "${LAYOUTS[@]}"; do
            [ "$l" = "$val" ] && echo "$l" && return
        done
    fi
    echo "master-stack"
}

TILING_WHITELIST=(
    "libreoffice.libreoffice-calc"
    "libreoffice.libreoffice-writer"
    "libreoffice.libreoffice-impress"
    "brave-browser.Brave-browser"
    "vivaldi-stable.Vivaldi-stable"
    "Navigator.firefox"
    "epiphany.epiphany"
    "chromium.Chromium"
    "obs.obs"
    "*.Xfce4-terminal"
    "*.Tilix"
    "*.Alacritty"
    "*.kitty"
    "*.Geany"
    "*.Gedit"
    "*.cudatext"
    "*.NotepadNext"
    "*.com.microsoft.VSCode"
    "*.Thunar"
    "*.Nemo"
    "*.Pcmanfm"
    "*.Caja"
)

is_tiling_whitelisted() {
    local wm_cls="$1"
    local pat
    for pat in "${TILING_WHITELIST[@]}"; do
        [[ "$wm_cls" == $pat ]] && return 0
    done
    return 1
}

is_win_normal_and_visible() {
    local wid_hex="$1"
    local state
    local wtype
    state=$(xprop -id "$wid_hex" _NET_WM_STATE 2>/dev/null)
    echo "$state" | grep -q "_NET_WM_STATE_HIDDEN" && return 1
    wtype=$(xprop -id "$wid_hex" _NET_WM_WINDOW_TYPE 2>/dev/null)
    # if [ -n "$wtype" ] && ! echo "$wtype" | grep -q "_NET_WM_WINDOW_TYPE_NORMAL"; then
    #     return 1
    # fi
    if echo "$wtype" | grep -qE "_NET_WM_WINDOW_TYPE_(DOCK|DESKTOP|SPLASH|NOTIFICATION|TOOLBAR|MENU)"; then
        return 1
    fi
    return 0
}

is_manual_float() {
    local wid_hex="$1"
    [ -f "$FLOAT_STATE_FILE" ] && grep -qi -w "$wid_hex" "$FLOAT_STATE_FILE"
}

is_manual_tile() {
    local wid_hex="$1"
    [ -f "$TILE_STATE_FILE" ] && grep -qi -w "$wid_hex" "$TILE_STATE_FILE"
}

is_win_tiled() {
    local wid_hex="$1"
    local wm_cls="$2"
    [ "$wm_cls" = "welcome-window.XTerm" ] && return 1
    [ "$wm_cls" = "idle-window.XTerm" ] && return 1
    is_manual_float "$wid_hex" && return 1
    if is_tiling_whitelisted "$wm_cls" || is_manual_tile "$wid_hex"; then
        return 0
    fi
    return 1
}

remove_from_state_file() {
    local file="$1"
    local wid_hex="$2"
    [ -f "$file" ] || return
    { grep -vi -w "$wid_hex" "$file" || true; } > "${file}.tmp" && mv "${file}.tmp" "$file"
}

make_win_float() {
    local wid_hex="$1"
    local wm_cls="$2"
    remove_from_state_file "$TILE_STATE_FILE" "$wid_hex"
    if is_tiling_whitelisted "$wm_cls"; then
        touch "$FLOAT_STATE_FILE"
        is_manual_float "$wid_hex" || echo "$wid_hex" >> "$FLOAT_STATE_FILE"
    fi
    get_workarea
    local fw=$((WA_W * 80 / 100))
    local fh=$((WA_H * 80 / 100))
    local fx=$((WA_X + (WA_W - fw) / 2))
    local fy=$((WA_Y + (WA_H - fh) / 2))
    wmctrl -i -r "$wid_hex" -b remove,maximized_vert,maximized_horz,fullscreen >/dev/null 2>&1
    wmctrl -i -r "$wid_hex" -b add,above >/dev/null 2>&1
    wmctrl -i -r "$wid_hex" -e "0,${fx},${fy},${fw},${fh}" >/dev/null 2>&1
}

make_win_tiled() {
    local wid_hex="$1"
    local wm_cls="$2"
    remove_from_state_file "$FLOAT_STATE_FILE" "$wid_hex"
    if ! is_tiling_whitelisted "$wm_cls"; then
        touch "$TILE_STATE_FILE"
        is_manual_tile "$wid_hex" || echo "$wid_hex" >> "$TILE_STATE_FILE"
    fi
    wmctrl -i -r "$wid_hex" -b remove,above >/dev/null 2>&1
}

get_workarea() {
    local raw
    raw=$(xprop -root _NET_WORKAREA 2>/dev/null | awk -F'=' '{print $2}' | tr -d ' ')
    WA_X=$(echo "$raw" | cut -d',' -f1)
    WA_Y=$(echo "$raw" | cut -d',' -f2)
    WA_W=$(echo "$raw" | cut -d',' -f3)
    WA_H=$(echo "$raw" | cut -d',' -f4)
    : "${WA_X:=0}" "${WA_Y:=16}" "${WA_W:=1600}" "${WA_H:=852}"
}

get_cur_ws_wins() {
    TILE_WINS=()
    FLOAT_WINS=()
    CUR_WS=$(xdotool get_desktop 2>/dev/null)
    [ -z "$CUR_WS" ] && return
    local all_wins
    local open_wins
    all_wins=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
    open_wins=$(echo "$all_wins" | "$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" --stdin)
    while read -r wid_hex ws_idx _ _ _ _ wm_cls _; do
        [ -z "$wid_hex" ] && continue
        [ "$ws_idx" != "$CUR_WS" ] && continue
        is_win_normal_and_visible "$wid_hex" || continue
        if is_win_tiled "$wid_hex" "$wm_cls"; then
            TILE_WINS+=("$wid_hex")
        else
            FLOAT_WINS+=("$wid_hex")
        fi
    done <<< "$open_wins"
}

move_resize_win() {
    local wid_hex="$1"
    local x="$2"
    local y="$3"
    local w="$4"
    local h="$5"
    x=$(( $x + ( $BORDER_W * 2 ) ))
    y=$(( $y + $TITLE_BAR_H ))
    w=$(( $w - ( $BORDER_W * 4 ) ))
    h=$(( $h - ( $TITLE_BAR_H * 2 ) ))
    [ "$w" -lt 100 ] && w=100
    [ "$h" -lt 100 ] && h=100
    wmctrl -i -r "$wid_hex" -b remove,maximized_vert,maximized_horz,fullscreen,above >/dev/null 2>&1
    wmctrl -i -r "$wid_hex" -e "0,${x},${y},${w},${h}" >/dev/null 2>&1
}

LAST_SIG=""

rebuild_layout() {
    local force="${1:-false}"
    get_cur_ws_wins
    local mode
    mode=$(get_cur_layout)
    local sig="${CUR_WS}:${mode}:${TILE_WINS[*]}"
    if [ "$force" != "true" ] && [ "$sig" = "$LAST_SIG" ]; then
        return
    fi
    LAST_SIG="$sig"
    local n=${#TILE_WINS[@]}
    [ "$n" -eq 0 ] && return
    get_workarea
    local rx=$((WA_X + GAP))
    local ry=$((WA_Y + GAP))
    local rw=$((WA_W - 2 * GAP))
    local rh=$((WA_H - 2 * GAP))
    if [ "$n" -eq 1 ]; then
        move_resize_win "${TILE_WINS[0]}" "$rx" "$ry" "$rw" "$rh"
        return
    fi
    case "$mode" in
        master-stack)
            local master_w=$(( (rw - GAP) / 2 ))
            local stack_w=$(( rw - master_w - GAP ))
            local stack_x=$(( rx + master_w + GAP ))
            move_resize_win "${TILE_WINS[0]}" "$rx" "$ry" "$master_w" "$rh"
            local m=$((n - 1))
            local total_stack_gaps=$((GAP * (m - 1)))
            local each_h=$(( (rh - total_stack_gaps) / m ))
            local idx
            for ((idx = 0; idx < m; idx++)); do
                local wid="${TILE_WINS[$((idx + 1))]}"
                local sy=$((ry + idx * (each_h + GAP)))
                local sh=$each_h
                [ "$idx" -eq $((m - 1)) ] && sh=$((ry + rh - sy))
                move_resize_win "$wid" "$stack_x" "$sy" "$stack_w" "$sh"
            done
            ;;
        dwindle)
            local i
            for ((i = 0; i < n; i++)); do
                local wid="${TILE_WINS[$i]}"
                if [ "$i" -eq $((n - 1)) ]; then
                    move_resize_win "$wid" "$rx" "$ry" "$rw" "$rh"
                elif [ $((i % 2)) -eq 0 ]; then
                    local w1=$(( (rw - GAP) / 2 ))
                    move_resize_win "$wid" "$rx" "$ry" "$w1" "$rh"
                    rx=$((rx + w1 + GAP))
                    rw=$((rw - w1 - GAP))
                else
                    local h1=$(( (rh - GAP) / 2 ))
                    move_resize_win "$wid" "$rx" "$ry" "$rw" "$h1"
                    ry=$((ry + h1 + GAP))
                    rh=$((rh - h1 - GAP))
                fi
            done
            ;;
        spiral)
            local i
            for ((i = 0; i < n; i++)); do
                local wid="${TILE_WINS[$i]}"
                if [ "$i" -eq $((n - 1)) ]; then
                    move_resize_win "$wid" "$rx" "$ry" "$rw" "$rh"
                else
                    local dir=$((i % 4))
                    case "$dir" in
                        0)
                            # Left
                            local w1=$(( (rw - GAP) / 2 ))
                            move_resize_win "$wid" "$rx" "$ry" "$w1" "$rh"
                            rx=$((rx + w1 + GAP))
                            rw=$((rw - w1 - GAP))
                            ;;
                        1)
                            # Top
                            local h1=$(( (rh - GAP) / 2 ))
                            move_resize_win "$wid" "$rx" "$ry" "$rw" "$h1"
                            ry=$((ry + h1 + GAP))
                            rh=$((rh - h1 - GAP))
                            ;;
                        2)
                            # Right
                            local w1=$(( (rw - GAP) / 2 ))
                            local w2=$((rw - w1 - GAP))
                            move_resize_win "$wid" $((rx + w2 + GAP)) "$ry" "$w1" "$rh"
                            rw=$w2
                            ;;
                        3)
                            # Bottom
                            local h1=$(( (rh - GAP) / 2 ))
                            local h2=$((rh - h1 - GAP))
                            move_resize_win "$wid" "$rx" $((ry + h2 + GAP)) "$rw" "$h1"
                            rh=$h2
                            ;;
                    esac
                fi
            done
            ;;
    esac
}

if [ "$1" = "--on-minimize-btn" ]; then
    ACTV_DEC=$(xdotool getactivewindow 2>/dev/null)
    [ -z "$ACTV_DEC" ] && exit 0
    ACTV_HEX=$(printf "0x%08x" "$ACTV_DEC" 2>/dev/null)
    CUR_WS=$(xdotool get_desktop 2>/dev/null)
    OPEN_WINS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh")
    ACTV_CLS=$(echo "$OPEN_WINS" | awk -v wid="$ACTV_HEX" 'tolower($1) == tolower(wid) {print $7; exit}')
    [ -z "$ACTV_CLS" ] && exit 0
    if ! is_win_tiled "$ACTV_HEX" "$ACTV_CLS"; then
        OTHER_WIN_CNT=0
        while read -r wid_hex ws_idx _ _ _ _ wm_cls _; do
            [ -z "$wid_hex" ] && continue
            [ "$ws_idx" != "$CUR_WS" ] && continue
            [ "${wid_hex,,}" = "${ACTV_HEX,,}" ] && continue
            [ "$wm_cls" = "welcome-window.XTerm" ] && continue
            [ "$wm_cls" = "idle-window.XTerm" ] && continue
            is_win_normal_and_visible "$wid_hex" || continue
            OTHER_WIN_CNT=$((OTHER_WIN_CNT + 1))
        done <<< "$OPEN_WINS"
        if [ "$OTHER_WIN_CNT" -ge 1 ]; then
            make_win_tiled "$ACTV_HEX" "$ACTV_CLS"
            rebuild_layout "true"
            exit 0
        fi
        make_win_tiled "$ACTV_HEX" "$ACTV_CLS"
    fi
    "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh" --mov-cur-win --away --prev
    rebuild_layout "true"
    exit 0
fi

if [ "$1" = "--on-maximize-btn" ]; then
    ACTV_DEC=$(xdotool getactivewindow 2>/dev/null)
    [ -z "$ACTV_DEC" ] && exit 0
    ACTV_HEX=$(printf "0x%08x" "$ACTV_DEC" 2>/dev/null)
    CUR_WS=$(xdotool get_desktop 2>/dev/null)
    OPEN_WINS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh")
    ACTV_CLS=$(echo "$OPEN_WINS" | awk -v wid="$ACTV_HEX" 'tolower($1) == tolower(wid) {print $7; exit}')
    [ -z "$ACTV_CLS" ] && exit 0
    OTHER_WIN_CNT=0
    SWAP_FLOAT_WID=""
    SWAP_FLOAT_CLS=""
    while read -r wid_hex ws_idx _ _ _ _ wm_cls _; do
        [ -z "$wid_hex" ] && continue
        [ "$ws_idx" != "$CUR_WS" ] && continue
        [ "${wid_hex,,}" = "${ACTV_HEX,,}" ] && continue
        [ "$wm_cls" = "welcome-window.XTerm" ] && continue
        [ "$wm_cls" = "idle-window.XTerm" ] && continue
        is_win_normal_and_visible "$wid_hex" || continue
        OTHER_WIN_CNT=$((OTHER_WIN_CNT + 1))
        if [ -z "$SWAP_FLOAT_WID" ] && ! is_win_tiled "$wid_hex" "$wm_cls"; then
            SWAP_FLOAT_WID="$wid_hex"
            SWAP_FLOAT_CLS="$wm_cls"
        fi
    done <<< "$OPEN_WINS"
    if is_win_tiled "$ACTV_HEX" "$ACTV_CLS"; then
        if [ "$OTHER_WIN_CNT" -ge 1 ]; then
            [ -n "$SWAP_FLOAT_WID" ] && make_win_tiled "$SWAP_FLOAT_WID" "$SWAP_FLOAT_CLS"
            make_win_float "$ACTV_HEX" "$ACTV_CLS"
            wmctrl -i -a "$ACTV_HEX" >/dev/null 2>&1
        fi
    else
        make_win_tiled "$ACTV_HEX" "$ACTV_CLS"
        if [ "$OTHER_WIN_CNT" -ge 1 ]; then
            "$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh" --mov-cur-win --plus
        fi
    fi
    rebuild_layout "true"
    exit 0
fi

if [ "$1" = "--toggle-float" ]; then
    ACTV_DEC=$(xdotool getactivewindow 2>/dev/null)
    [ -z "$ACTV_DEC" ] && exit 0
    ACTV_HEX=$(printf "0x%08x" "$ACTV_DEC" 2>/dev/null)
    CUR_WS=$(xdotool get_desktop 2>/dev/null)
    OPEN_WINS=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh")
    ACTV_CLS=$(echo "$OPEN_WINS" | awk -v wid="$ACTV_HEX" 'tolower($1) == tolower(wid) {print $7; exit}')
    [ -z "$ACTV_CLS" ] && exit 0
    if is_win_tiled "$ACTV_HEX" "$ACTV_CLS"; then
        # Focus on TILED -> become float, and swap places only if already have 1 floating win in cur ws
        SWAP_FLOAT_WID=""
        SWAP_FLOAT_CLS=""
        while read -r wid_hex ws_idx _ _ _ _ wm_cls _; do
            [ -z "$wid_hex" ] && continue
            [ "$ws_idx" != "$CUR_WS" ] && continue
            [ "${wid_hex,,}" = "${ACTV_HEX,,}" ] && continue
            [ "$wm_cls" = "welcome-window.XTerm" ] && continue
            [ "$wm_cls" = "idle-window.XTerm" ] && continue
            is_win_normal_and_visible "$wid_hex" || continue
            if ! is_win_tiled "$wid_hex" "$wm_cls"; then
                SWAP_FLOAT_WID="$wid_hex"
                SWAP_FLOAT_CLS="$wm_cls"
                break
            fi
        done <<< "$OPEN_WINS"
        [ -n "$SWAP_FLOAT_WID" ] && make_win_tiled "$SWAP_FLOAT_WID" "$SWAP_FLOAT_CLS"
        make_win_float "$ACTV_HEX" "$ACTV_CLS"
        wmctrl -i -a "$ACTV_HEX" >/dev/null 2>&1
    else
        # Focus on FLOATING -> become tiled
        make_win_tiled "$ACTV_HEX" "$ACTV_CLS"
    fi
    rebuild_layout "true"
    exit 0
fi

if [ "$1" = "--next" ] || [ "$1" = "--prev" ]; then
    CUR_MODE=$(get_cur_layout)
    TOTAL=${#LAYOUTS[@]}
    CUR_IDX=0
    for i in "${!LAYOUTS[@]}"; do
        if [ "${LAYOUTS[$i]}" = "$CUR_MODE" ]; then
            CUR_IDX=$i
            break
        fi
    done
    if [ "$1" = "--prev" ]; then
        NEXT_IDX=$(( (CUR_IDX - 1 + TOTAL) % TOTAL ))
    else
        NEXT_IDX=$(( (CUR_IDX + 1) % TOTAL ))
    fi
    echo "${LAYOUTS[$NEXT_IDX]}" > "$STATE_FILE"
    rebuild_layout "true"
    exit 0
fi

if [ "$1" = "--once" ]; then
    rebuild_layout "true"
    exit 0
fi

enforce_float_above() {
    local cur_ws
    cur_ws=$(xdotool get_desktop 2>/dev/null)
    [ -z "$cur_ws" ] && return
    local all_wins
    all_wins=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
    local open_wins
    open_wins=$(echo "$all_wins" | "$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" --stdin)
    while read -r wid_hex ws_idx _ _ _ _ wm_cls _; do
        [ -z "$wid_hex" ] && continue
        [ "$ws_idx" != "$cur_ws" ] && continue
        [ "$wm_cls" = "welcome-window.XTerm" ] && continue
        [ "$wm_cls" = "idle-window.XTerm" ] && continue
        if ! is_win_tiled "$wid_hex" "$wm_cls"; then
            wmctrl -i -r "$wid_hex" -b add,above >/dev/null 2>&1
        else
            wmctrl -i -r "$wid_hex" -b remove,above >/dev/null 2>&1
        fi
    done <<< "$open_wins"
    local top_wids
    top_wids=$(echo "$all_wins" | awk '(\
    $7 == "welcome-window.XTerm" || \
    $7 == "idle-window.XTerm" || \
    $7 == "xfce4-panel.Xfce4-panel" || \
    false) {print $1}')
    for wid_hex in $top_wids; do
        [ -n "$wid_hex" ] && wmctrl -i -r "$wid_hex" -b add,above >/dev/null 2>&1
    done
    local tux_wids
    tux_wids=$(echo "$all_wins" | awk '$7 == "xpenguins.Xpenguins" {print $1}')
    for wid_hex in $tux_wids; do
        [ -n "$wid_hex" ] && wmctrl -i -r "$wid_hex" -b add,above >/dev/null 2>&1
    done
}

enforce_float_above
rebuild_layout "false"

xprop -root -spy _NET_CLIENT_LIST _NET_CURRENT_DESKTOP _NET_ACTIVE_WINDOW 2>/dev/null | while read -r ln; do
    case "$ln" in
        _NET_ACTIVE_WINDOW*)
            enforce_float_above
            ;;
        *)
            while read -r -t 0.15 _; do :; done
            enforce_float_above
            rebuild_layout "false"
            ;;
    esac
done
