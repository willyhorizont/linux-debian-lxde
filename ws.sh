#!/bin/bash

SCRIPT_NAME="ws.sh"

case "$DESKTOP_SESSION" in
    i3)
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool jq || exit 1
        ;;
    *)
        # LXDE|openbox or any EWMH compliant WM
        "$HOME/willyhorizont.github.io/linux-debian-lxde/handle-deps.sh" --name "$SCRIPT_NAME" wmctrl xprop xdotool || exit 1
        ;;
esac

IS_UNTRAIL_MODE=false
IS_NUMERIZE_MODE=false
IS_EMPTY_WS_MODE=false
SHOW_WINS=false
REVERSE_ORDER=false
USE_PANGO=false
MAX_WIDTH=0
MOCK_DATA=""
PREF=""
SUFF=""

declare -A ALL_MODES
ALL_MODES=(
    ["tint2"]="tint2"
    ["xfce4-panel"]="xfce4-panel"
)

MODE="${ALL_MODES["tint2"]}"
GENMON_ID=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --untrail-mode)
            IS_UNTRAIL_MODE=true
            shift
            ;;
        --numerize-mode)
            IS_NUMERIZE_MODE=true
            shift
            ;;
        --empty-ws-mode)
            IS_EMPTY_WS_MODE=true
            shift
            ;;
        --show-wins)
            SHOW_WINS=true
            shift
            ;;
        --rev)
            REVERSE_ORDER=true
            shift
            ;;
        --pango)
            USE_PANGO=true
            shift
            ;;
        --max-width)
            MAX_WIDTH="$2"
            shift 2
            ;;
        --data)
            MOCK_DATA="$2"
            shift 2
            ;;
        --mode)
            if [[ -n "$2" && -n "${ALL_MODES["$2"]}" ]]; then
                MODE="${ALL_MODES["$2"]}"
            fi
            shift 2
            ;;
        --genmon-id)
            GENMON_ID="$2"
            shift 2
            ;;
        --pref)
            PREF="$2"
            shift 2
            ;;
        --suff)
            SUFF="$2"
            shift 2
            ;;
        *)
            shift
            ;;
    esac
done

fetch_workspaces() {
    WS_NAMES=()
    WS_RAW_NAMES=()
    WS_WIN_COUNTS=()
    WS_FOCUSED=()
    CUR_IDX=0
    local idx=0
    if [ -n "$MOCK_DATA" ]; then
        IFS='|' read -ra items <<< "$MOCK_DATA"
        for item in "${items[@]}"; do
            if [ -z "$item" ]; then continue; fi
            if [[ "$item" == *"*" ]]; then
                local clean_nm="${item%\*}"
                WS_NAMES+=("$clean_nm")
                WS_RAW_NAMES+=("$clean_nm")
                WS_WIN_COUNTS+=(0)
                WS_FOCUSED+=("true")
                CUR_IDX=$idx
            else
                WS_NAMES+=("$item")
                WS_RAW_NAMES+=("$item")
                WS_WIN_COUNTS+=(0)
                WS_FOCUSED+=("false")
            fi
            idx=$((idx + 1))
        done
    else
        case "$DESKTOP_SESSION" in
            i3)
                local ws_data
                local tree_data
                local ws_counts_map
                ws_data=$(i3-msg -t get_workspaces 2>/dev/null)
                [ -z "$ws_data" ] && return 1
                tree_data=$(i3-msg -t get_tree 2>/dev/null)
                local ignore_file="$HOME/willyhorizont.github.io/.config/i3/.windowignore"
                [ ! -f "$ignore_file" ] && ignore_file="$HOME/willyhorizont.github.io/.config/.windowignore"
                local ignore_rules_json="[]"
                if [ -f "$ignore_file" ]; then
                    ignore_rules_json=$(awk '
                        BEGIN { printf "[" ; first = 1 }
                        {
                            gsub(/^[ \t]+|[ \t]+$/, "");
                            if ($0 == "" || $0 ~ /^#/) next;
                            col1 = $1;
                            sub(/^[^ \t]+[ \t]*/, "");
                            title = $0;
                            n = length(col1);
                            best_pos = 0;
                            best_dist = n + 1;
                            for (k = 1; k <= n; k++) {
                                if (substr(col1, k, 1) == ".") {
                                    dist = k - (n + 1) / 2;
                                    if (dist < 0) dist = -dist;
                                    if (dist < best_dist) {
                                        best_dist = dist;
                                        best_pos = k;
                                    }
                                }
                            }
                            if (best_pos > 0) {
                                inst = substr(col1, 1, best_pos - 1);
                                cls  = substr(col1, best_pos + 1);
                            } else {
                                inst = col1;
                                cls  = col1;
                            }
                            gsub(/\\/, "\\\\", inst); gsub(/"/, "\\\"", inst);
                            gsub(/\\/, "\\\\", cls);  gsub(/"/, "\\\"", cls);
                            gsub(/\\/, "\\\\", title); gsub(/"/, "\\\"", title);
                            if (!first) printf ",";
                            first = 0;
                            printf "{\"inst\":\"%s\",\"cls\":\"%s\",\"title\":\"%s\"}", inst, cls, title;
                        }
                        END { printf "]" }
                    ' "$ignore_file")
                fi
                ws_counts_map=$(echo "$tree_data" | jq -r --argjson rules "$ignore_rules_json" '
                    [.. | objects | select(.type == "workspace")] |
                    map({
                        key: .name,
                        value: ([.. | objects | select(.window != null) |
                            . as $win |
                            select(([
                                $rules[] |
                                select(
                                    ($win.window_properties.instance == .inst) and
                                    ($win.window_properties.class == .cls) and
                                    (.title == "" or (($win.window_properties.title // "") | test(.title)))
                                )
                            ] | length) == 0)
                        ] | length)
                    }) | from_entries
                ')
                local parsed_ws
                parsed_ws=$(echo "$ws_data" | jq -r '.[] | "\(.name) \(.focused)"')
                [ "$REVERSE_ORDER" = true ] && parsed_ws=$(echo "$parsed_ws" | tac)
                while read -r name focused; do
                    if [ -z "$name" ]; then continue; fi
                    local win_cnt=0
                    [ -n "$ws_counts_map" ] && win_cnt=$(echo "$ws_counts_map" | jq -r --arg k "$name" '.[$k] // 0')
                    WS_NAMES+=("$name")
                    WS_RAW_NAMES+=("$name")
                    WS_WIN_COUNTS+=("$win_cnt")
                    WS_FOCUSED+=("$focused")
                    [ "$focused" = "true" ] && CUR_IDX=$idx
                    idx=$((idx + 1))
                done <<< "$parsed_ws"
                ;;
            *)
                # LXDE|openbox or any EWMH compliant WM
                local ls_ws
                ls_ws=$("$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" | awk '{print $2}')
                local cur_ws_i
                local max_open_wins_ws_i
                local max_non_empty_or_cur_ws_i
                local ws_nms_len_nu
                cur_ws_i=$(xdotool get_desktop 2>/dev/null)
                max_open_wins_ws_i=-1
                if [ -n "$ls_ws" ]; then
                    max_open_wins_ws_i=$(echo "$ls_ws" | sort -nu | tail -n 1)
                fi
                if [ "$cur_ws_i" -gt "$max_open_wins_ws_i" ]; then
                    max_non_empty_or_cur_ws_i=$cur_ws_i
                else
                    max_non_empty_or_cur_ws_i=$max_open_wins_ws_i
                fi
                if [ "$max_non_empty_or_cur_ws_i" -lt 0 ]; then
                    max_non_empty_or_cur_ws_i=0
                fi
                ws_nms_len_nu=$((max_non_empty_or_cur_ws_i + 1))
                local ws_nms_len
                ws_nms_len=$(xdotool get_num_desktops 2>/dev/null)
                if [ "$ws_nms_len" -ne "$ws_nms_len_nu" ]; then
                    "$HOME/willyhorizont.github.io/linux-debian-lxde/set-num-ws.sh" "$ws_nms_len_nu"
                    ws_nms_len="$ws_nms_len_nu"
                fi
                [ "$IS_UNTRAIL_MODE" = true ] && return 0
                local start_loop
                local end_loop
                local step
                if [ "$REVERSE_ORDER" = true ]; then
                    start_loop=$((ws_nms_len - 1))
                    end_loop=0
                    step=-1
                else
                    start_loop=0
                    end_loop=$((ws_nms_len - 1))
                    step=1
                fi
                local ws_nms
                ws_nms=$(xprop -root _NET_DESKTOP_NAMES 2>/dev/null | awk -F'"' '{for(i=2; i<=NF; i+=2) {gsub(/[^0-9]/, "", $i); print ($i != "" ? $i : "404")}}')
                local i
                local exact_win_cnt
                local open_wins_count
                local ws_disp_nm
                local el
                for ((i = start_loop; step == 1 ? i <= end_loop : i >= end_loop; i += step)); do
                    exact_win_cnt=0
                    [ -n "$ls_ws" ] && exact_win_cnt=$(echo "$ls_ws" | grep -c -w "$i")
                    if [ "$SHOW_WINS" = true ]; then
                        open_wins_count=$exact_win_cnt
                    else
                        [ "$exact_win_cnt" -gt 0 ] && open_wins_count=1 || open_wins_count=0
                    fi
                    if [ "$open_wins_count" -eq 0 ] && [ "$i" -ne "$cur_ws_i" ]; then
                        continue
                    fi
                    ws_disp_nm=$(echo "$ws_nms" | awk -v ws_i="$i" 'NR == ws_i + 1 {print $0}')
                    if [ "$SHOW_WINS" = true ]; then
                        el="${open_wins_count}wins@ws${ws_disp_nm}"
                    else
                        el="${ws_disp_nm}"
                    fi
                    WS_NAMES+=("$el")
                    WS_RAW_NAMES+=("$ws_disp_nm")
                    WS_WIN_COUNTS+=("$exact_win_cnt")
                    if [ "$i" -eq "$cur_ws_i" ]; then
                        WS_FOCUSED+=("true")
                        CUR_IDX=$idx
                    else
                        WS_FOCUSED+=("false")
                    fi
                    idx=$((idx + 1))
                done
                ;;
        esac
    fi
    [ "${#WS_NAMES[@]}" -eq 0 ] && return 1
    return 0
}

item_visual_width() {
    local text="$1"
    local is_focused="$2"
    local len=${#text}
    if [ "$USE_PANGO" = true ]; then
        echo "$len"
    else
        [ "$is_focused" = "true" ] && echo $((len + 1)) || echo "$len"
    fi
}

calc_range_width() {
    local l="$1"
    local r="$2"
    local n=${#WS_NAMES[@]}
    local total=0
    local count=0
    local start_mid=0
    local end_mid=$((n - 1))
    if [ "$l" -gt 1 ]; then
        local foc="false"
        { [ "$CUR_IDX" -eq 0 ] || [ "$CUR_IDX" -eq "$l" ]; } && foc="true"
        total=$((total + $(item_visual_width "${WS_NAMES[0]}...${WS_NAMES[$l]}" "$foc")))
        count=$((count + 1))
        start_mid=$((l + 1))
    fi
    [ "$r" -lt $((n - 2)) ] && end_mid=$((r - 1))
    local i
    for ((i = start_mid; i <= end_mid; i++)); do
        total=$((total + $(item_visual_width "${WS_NAMES[$i]}" "${WS_FOCUSED[$i]}")))
        count=$((count + 1))
    done
    if [ "$r" -lt $((n - 2)) ]; then
        local foc="false"
        { [ "$CUR_IDX" -eq "$r" ] || [ "$CUR_IDX" -eq $((n - 1)) ]; } && foc="true"
        total=$((total + $(item_visual_width "${WS_NAMES[$r]}...${WS_NAMES[$((n - 1))]}" "$foc")))
        count=$((count + 1))
    fi
    [ "$count" -gt 1 ] && total=$((total + count - 1))
    echo "$total"
}

build_visible_items() {
    FINAL_TEXTS=()
    FINAL_FOCUS=()
    local n=${#WS_NAMES[@]}
    local l=0
    local r=$((n - 1))
    local eff_max_width=0
    if [ "$MAX_WIDTH" -gt 0 ]; then
        eff_max_width=$((MAX_WIDTH - ${#PREF} - ${#SUFF}))
        [ "$eff_max_width" -lt 1 ] && eff_max_width=1
    fi
    if [ "$eff_max_width" -gt 0 ] && [ "$(calc_range_width 0 $((n - 1)))" -gt "$eff_max_width" ]; then
        l=$CUR_IDX
        r=$CUR_IDX
        while true; do
            local expanded=false
            if [ "$l" -gt 0 ]; then
                local next_l=$((l - 1))
                [ "$next_l" -eq 1 ] && next_l=0
                if [ "$(calc_range_width "$next_l" "$r")" -le "$eff_max_width" ]; then
                    l=$next_l
                    expanded=true
                fi
            fi
            if [ "$r" -lt $((n - 1)) ]; then
                local next_r=$((r + 1))
                [ "$next_r" -eq $((n - 2)) ] && next_r=$((n - 1))
                if [ "$(calc_range_width "$l" "$next_r")" -le "$eff_max_width" ]; then
                    r=$next_r
                    expanded=true
                fi
            fi
            [ "$expanded" = false ] && break
        done
    fi
    local start_mid=0
    local end_mid=$((n - 1))
    if [ "$l" -gt 1 ]; then
        local foc="false"
        { [ "$CUR_IDX" -eq 0 ] || [ "$CUR_IDX" -eq "$l" ]; } && foc="true"
        FINAL_TEXTS+=("${WS_NAMES[0]}...${WS_NAMES[$l]}")
        FINAL_FOCUS+=("$foc")
        start_mid=$((l + 1))
    fi
    [ "$r" -lt $((n - 2)) ] && end_mid=$((r - 1))
    local i
    for ((i = start_mid; i <= end_mid; i++)); do
        FINAL_TEXTS+=("${WS_NAMES[$i]}")
        FINAL_FOCUS+=("${WS_FOCUSED[$i]}")
    done
    if [ "$r" -lt $((n - 2)) ]; then
        local foc="false"
        { [ "$CUR_IDX" -eq "$r" ] || [ "$CUR_IDX" -eq $((n - 1)) ]; } && foc="true"
        FINAL_TEXTS+=("${WS_NAMES[$r]}...${WS_NAMES[$((n - 1))]}")
        FINAL_FOCUS+=("$foc")
    fi
}

format_element() {
    local el="$1"
    local is_focused="$2"
    if [ "$is_focused" = "true" ]; then
        [ "$USE_PANGO" = true ] && echo "<span background='#00ADD8' foreground='#000000'> ${el} </span>" || echo "${el}*"
    else
        [ "$USE_PANGO" = true ] && echo "<span background='#000000' foreground='#CCFF00'> ${el} </span>" || echo "${el}"
    fi
}

render_output() {
    local indic_output=""
    local sep_styled="|"
    if [ "$USE_PANGO" = true ] || [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
        sep_styled="<span background='#000000' foreground='#FF1493'>|</span>"
    fi
    local i
    for ((i = 0; i < ${#FINAL_TEXTS[@]}; i++)); do
        local el_styled
        if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
            local safe_el
            safe_el=$("$HOME/willyhorizont.github.io/linux-debian-lxde/escape-xml.sh" "${FINAL_TEXTS[$i]}")
            if [ "${FINAL_FOCUS[$i]}" = "true" ]; then
                el_styled="<span background='#00ADD8' foreground='#000000'> ${safe_el} </span>"
            else
                el_styled="<span background='#000000' foreground='#CCFF00'> ${safe_el} </span>"
            fi
        else
            el_styled=$(format_element "${FINAL_TEXTS[$i]}" "${FINAL_FOCUS[$i]}")
        fi
        if [ -z "$indic_output" ]; then
            indic_output="$el_styled"
        else
            indic_output="${indic_output}${sep_styled}${el_styled}"
        fi
    done
    local ws_tooltip_lines=""
    for ((i = 0; i < ${#WS_RAW_NAMES[@]}; i++)); do
        local line="[${WS_RAW_NAMES[$i]}] ${WS_WIN_COUNTS[$i]} windows"
        if [ -z "$ws_tooltip_lines" ]; then
            ws_tooltip_lines="$line"
        else
            ws_tooltip_lines="${ws_tooltip_lines}
${line}"
        fi
    done
    TOOLTIP_TXT="$SCRIPT_NAME"
    [ -n "$ws_tooltip_lines" ] && TOOLTIP_TXT="${TOOLTIP_TXT}
${ws_tooltip_lines}"
    TOOLTIP_TXT="${TOOLTIP_TXT}
click to open rofi-windows-task-view-mac-mission-control.sh"
    if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
        local safe_pref
        local safe_suff
        safe_pref=$("$HOME/willyhorizont.github.io/linux-debian-lxde/escape-xml.sh" "$PREF")
        safe_suff=$("$HOME/willyhorizont.github.io/linux-debian-lxde/escape-xml.sh" "$SUFF")
        local click_cmd="$HOME/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh"
        printf "<txt>%s%s%s</txt>\n" "$safe_pref" "$indic_output" "$safe_suff"
        printf "<txtclick>%s</txtclick>\n" "$("$HOME/willyhorizont.github.io/linux-debian-lxde/escape-xml.sh" "$click_cmd")"
        printf "<tool>%s</tool>\n" "$("$HOME/willyhorizont.github.io/linux-debian-lxde/escape-xml.sh" "$TOOLTIP_TXT")"
    elif [ "$USE_PANGO" = true ]; then
        echo "${PREF}${indic_output}${SUFF}"
    else
        echo "${PREF}${indic_output}${SUFF} "
    fi
    printf "\e[2J%s\n" "$TOOLTIP_TXT" 1>&2
}

close_desktop_mgr() {
    nemo-desktop --quit >/dev/null 2>&1
    pcmanfm --desktop-off >/dev/null 2>&1
    xfdesktop --quit >/dev/null 2>&1
    # pkill -9 -f "spacefm --desktop" 2>/dev/null
    # pkill -9 -f "caja --force-desktop --no-default-window" 2>/dev/null
    for wid_hex in "$@"; do
        [ -n "$wid_hex" ] && xdotool windowclose "$wid_hex" >/dev/null 2>&1
    done
}

PREV_WS_I=""

handle_change() {
    if [ "$IS_EMPTY_WS_MODE" = true ]; then
        local cur_ws_i
        local all_wins
        local open_wins_data
        local cur_ws_wins
        local cur_ws_welcome_win
        local other_ws_welcome_win
        cur_ws_i=$(xdotool get_desktop 2>/dev/null)
        all_wins=$("$HOME/willyhorizont.github.io/linux-debian-lxde/wmctrl-lxcapg.sh")
        open_wins_data=$(echo "$all_wins" | "$HOME/willyhorizont.github.io/linux-debian-lxde/get-open-wins.sh" --stdin)
        cur_ws_wins=$(echo "$open_wins_data" | awk -v ws="$cur_ws_i" '$2 == ws && !(\
            ($7 == "welcome-window.XTerm"                            ) || \
            ($7 == "idle-window.XTerm"                               ) || \
        false) {print $1}')
        cur_ws_welcome_win=$(echo "$all_wins" | awk -v ws="$cur_ws_i" '$2 == ws && $7 == "welcome-window.XTerm" {print $1}')
        other_ws_welcome_win=$(echo "$all_wins" | awk -v ws="$cur_ws_i" '$2 != ws && $7 == "welcome-window.XTerm" {print $1}')
        case "$DESKTOP_SESSION" in
            i3)
                local cur_ws_desktop_mgr
                local other_ws_desktop_mgr
                cur_ws_desktop_mgr=$(echo "$all_wins" | awk -v ws="$cur_ws_i" '$2 == ws && (\
                    ($7 == "nemo-desktop.Nemo-desktop"     && $9 == "Desktop") || \
                    ($7 == "spacefm.Spacefm"               && $9 == "spacefm") || \
                    ($7 == "pcmanfm.Pcmanfm"               && $9 == "pcmanfm") || \
                    ($7 == "xfdesktop.Xfdesktop"           && $9 == "Desktop") || \
                    ($7 == "desktop_window.Caja"           && $9 == "Desktop") || \
                false) {print $1}')
                other_ws_desktop_mgr=$(echo "$all_wins" | awk -v ws="$cur_ws_i" '$2 != ws && (\
                    ($7 == "nemo-desktop.Nemo-desktop"     && $9 == "Desktop") || \
                    ($7 == "spacefm.Spacefm"               && $9 == "spacefm") || \
                    ($7 == "pcmanfm.Pcmanfm"               && $9 == "pcmanfm") || \
                    ($7 == "xfdesktop.Xfdesktop"           && $9 == "Desktop") || \
                    ($7 == "desktop_window.Caja"           && $9 == "Desktop") || \
                false) {print $1}')
                if [ -n "$cur_ws_wins" ]; then
                    close_desktop_mgr $cur_ws_desktop_mgr $other_ws_desktop_mgr
                else
                    [ -n "$other_ws_desktop_mgr" ] && close_desktop_mgr $other_ws_desktop_mgr
                    [ -z "$cur_ws_desktop_mgr" ] && setsid -f "$HOME/willyhorizont.github.io/linux-debian-lxde/setup-desktop-manager.sh" </dev/null >/dev/null 2>&1
                fi
                ;;
        esac
        case "$DESKTOP_SESSION" in
            LXDE|openbox|i3|awesome)
                if [ -n "$cur_ws_wins" ]; then
                    for wid_hex in $cur_ws_welcome_win $other_ws_welcome_win; do
                        [ -n "$wid_hex" ] && xdotool windowclose "$wid_hex" >/dev/null 2>&1
                    done
                    PREV_WS_I=""
                else
                    for wid_hex in $other_ws_welcome_win; do
                        [ -n "$wid_hex" ] && xdotool windowclose "$wid_hex" >/dev/null 2>&1
                    done
                    if [ "$cur_ws_i" != "$PREV_WS_I" ] && [ -z "$cur_ws_welcome_win" ] && ! pgrep -f "xterm.*-name idle-window" >/dev/null 2>&1; then
                        pkill -9 -f "xterm.*-name welcome-window" 2>/dev/null
                        setsid -f xterm -name "welcome-window" -geometry 88x33 -hold -e fastfetch </dev/null >/dev/null 2>&1
                    fi
                    PREV_WS_I="$cur_ws_i"
                fi
                ;;
        esac
        return 0
    fi
    case "$DESKTOP_SESSION" in
        LXDE|openbox)
            "$HOME/willyhorizont.github.io/linux-debian-lxde/toggle-desktop.sh" --unshow >/dev/null 2>&1
            ;;
    esac
    fetch_workspaces || return 0
    if [ "$IS_NUMERIZE_MODE" = true ]; then
        case "$DESKTOP_SESSION" in
            LXDE|openbox)
                WS_NMS_LEN=$(xdotool get_num_desktops 2>/dev/null)
                python3 "$HOME/willyhorizont.github.io/linux-debian-lxde/numrz-wrkspc.py" "${WS_NMS_LEN:-1}"
                ;;
        esac
    fi
    [ "$IS_UNTRAIL_MODE" = true ] && return 0
    build_visible_items
    render_output
}

if [ -n "$MOCK_DATA" ]; then
    handle_change
    exit 0
fi

handle_change

if [ "$MODE" = "${ALL_MODES["xfce4-panel"]}" ]; then
    [ -z "$GENMON_ID" ] && exit 0
    case "$DESKTOP_SESSION" in
        i3)
            pgrep -f ".*i3-msg -t subscribe -m.*workspace.*window.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*" >/dev/null && exit 0
            setsid -f bash -c 'i3-msg -t subscribe -m '\''["workspace", "window"]'\'' 2>/dev/null | while read -r event; do if echo "$event" | jq -e '\''.container.window_properties | ((.instance == "nemo-desktop" and .class == "Nemo-desktop" and .title == "Desktop") or (.instance == "spacefm" and .class == "Spacefm" and .title == "spacefm") or (.instance == "pcmanfm" and .class == "Pcmanfm" and .title == "pcmanfm") or (.instance == "xfdesktop" and .class == "Xfdesktop" and .title == "Desktop") or (.instance == "desktop_window" and .class == "Caja" and .title == "Desktop"))'\'' >/dev/null 2>&1; then continue; fi; sleep 0.2; pgrep -x "xfce4-panel" >/dev/null && xfce4-panel --plugin-event="$1:refresh:bool:true" >/dev/null 2>&1; done' _ "$GENMON_ID" >/dev/null 2>&1
            ;;
        LXDE|openbox)
            # LXDE|openbox or any EWMH compliant WM
            pgrep -f ".*xprop -root -spy _NET_ACTIVE_WINDOW _NET_CURRENT_DESKTOP _NET_NUMBER_OF_DESKTOPS.*xfce4-panel.*--plugin-event.*:refresh:bool:true.*" >/dev/null && exit 0
            setsid -f bash -c 'xprop -root -spy _NET_ACTIVE_WINDOW _NET_CURRENT_DESKTOP _NET_NUMBER_OF_DESKTOPS 2>/dev/null | while read -r ln; do sleep 0.2; case "$ln" in _NET_ACTIVE_WINDOW*) case "$DESKTOP_SESSION" in LXDE|openbox) "$HOME/willyhorizont.github.io/linux-debian-lxde/toggle-desktop.sh" --on-active-window-change >/dev/null 2>&1 ;; *) [ "$IS_EMPTY_WS_MODE" = true ] && handle_change ;; esac ;; *) pgrep -x "xfce4-panel" >/dev/null && xfce4-panel --plugin-event="$1:refresh:bool:true" >/dev/null 2>&1 ;; esac; done' _ "$GENMON_ID" >/dev/null 2>&1
            ;;
    esac
    exit 0
fi

case "$DESKTOP_SESSION" in
    i3)
        i3-msg -t subscribe -m '["workspace", "window"]' 2>/dev/null | while read -r event; do
            if echo "$event" | jq -e '.container.window_properties | (
                (.instance == "nemo-desktop"     and .class == "Nemo-desktop"   and .title == "Desktop") or
                (.instance == "spacefm"          and .class == "Spacefm"        and .title == "spacefm") or
                (.instance == "pcmanfm"          and .class == "Pcmanfm"        and .title == "pcmanfm") or
                (.instance == "xfdesktop"        and .class == "Xfdesktop"      and .title == "Desktop") or
                (.instance == "desktop_window"   and .class == "Caja"           and .title == "Desktop") or
                false)' >/dev/null 2>&1; then
                continue
            fi
            sleep 0.2
            handle_change
        done
        ;;
    *)
        # LXDE|openbox or any EWMH compliant WM
        xprop -root -spy _NET_ACTIVE_WINDOW _NET_CURRENT_DESKTOP _NET_NUMBER_OF_DESKTOPS 2>/dev/null | while read -r ln; do
            sleep 0.2
            case "$ln" in
                _NET_ACTIVE_WINDOW*)
                    case "$DESKTOP_SESSION" in
                        LXDE|openbox)
                            "$HOME/willyhorizont.github.io/linux-debian-lxde/toggle-desktop.sh" --on-active-window-change >/dev/null 2>&1
                            ;;
                        *)
                            [ "$IS_EMPTY_WS_MODE" = true ] && handle_change
                            ;;
                    esac
                    ;;
                *)
                    handle_change
                    ;;
            esac
        done
        ;;
esac
