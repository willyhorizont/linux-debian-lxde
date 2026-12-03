#!/bin/bash

C_BLUE="\e[1;38;2;0;173;216m"
C_GREEN="\e[1;38;2;204;255;0m"
C_RED="\e[1;38;2;255;20;147m"
C_RESET="\e[0m"
printf "${C_BLUE}[${C_GREEN}%s${C_BLUE}]@[${C_RED}%s${C_BLUE}]${C_RESET}\n" "$(LC_TIME=C date '+%a-%d-%b-%Y|%I:%M:%S%p')" "$*"
