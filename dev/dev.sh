#!/bin/bash

REPO="linux-debian-lxde"
V="0.23.1"
PV="$HOME/Codes/dev/$REPO-$V"
rm -rf "$PV"
mkdir -p "$PV"
cd "$PV"
git clone --branch "$V" --depth 1 "https://github.com/willyhorizont/$REPO.git" .
cd "$HOME"
