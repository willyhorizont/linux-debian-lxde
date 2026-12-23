#!/bin/bash

ws_nms_len_nu="$1"

case "$DESKTOP_SESSION" in
    awesome)
        awesome-client "_G.tgt_ws_nm = '$ws_nms_len_nu'; dofile('$HOME/willyhorizont.github.io/linux-debian-lxde/awesome/set-num-ws.lua')"
        ;;
    *)
        # LXDE|openbox or any EWMH compliant WM [_NET_NUMBER_OF_DESKTOPS]
        xdotool set_num_desktops "$ws_nms_len_nu"
        # wmctrl -n "$ws_nms_len_nu"
        ;;
esac
