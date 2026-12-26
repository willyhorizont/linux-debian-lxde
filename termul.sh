#!/bin/bash

x-terminal-emulator \
    -xrm "*background: #000000" \
    -xrm "*foreground: #E5E5E5" \
    -xrm "*color0: #000000" \
    -xrm "*color1: #CD0000" \
    -xrm "*color2: #00CD00" \
    -xrm "*color3: #CDCD00" \
    -xrm "*color4: #0000EE" \
    -xrm "*color5: #CD00CD" \
    -xrm "*color6: #00CDCD" \
    -xrm "*color7: #E5E5E5" \
    -xrm "*color8: #7F7F7F" \
    -xrm "*color9: #FF0000" \
    -xrm "*color10: #00FF00" \
    -xrm "*color11: #FFFF00" \
    -xrm "*color12: #5C5CFF" \
    -xrm "*color13: #FF00FF" \
    -xrm "*color14: #00FFFF" \
    -xrm "*color15: #FFFFFF" \
    "$@"
