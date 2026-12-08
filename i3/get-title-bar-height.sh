#!/bin/bash

i3-msg -t get_tree | jq '.. | objects | select(.focused == true) | .deco_rect.height'
