#!/bin/bash
set -e

ARCH=$(dpkg --print-architecture)
HOST="https://repo.vivaldi.com"
REPO_PATH="archive/deb"
BASE_URL="${HOST}/${REPO_PATH}"

PKG_URL="${BASE_URL}/dists/stable/main/binary-${ARCH}/Packages"
DEB_FILE="/tmp/vivaldi-stable_${ARCH}.deb"

echo "Checking Vivaldi latest version for [${ARCH}] architecture"
REL_PATH=$(curl -fsSL "$PKG_URL" | awk -v RS="" '/^Package: vivaldi-stable\n/ {
    match($0, /Filename: ([^\n]+)/, f)
    print f[1]
}' | sort -V | tail -n1)

if [ -z "$REL_PATH" ]; then
    echo "Error: Failed to find vivaldi-stable package path"
    exit 1
fi

DEB_NAME=$(basename "$REL_PATH")
DOWNLOAD_URL="${BASE_URL}/${REL_PATH}"

echo "Downloading Vivaldi version [${DEB_NAME}]"
curl -fSL "$DOWNLOAD_URL" -o "$DEB_FILE"

echo "Installing Vivaldi"
sudo apt install --no-install-recommends -y "$DEB_FILE"

echo "Cleaning up installation file"
rm -f "$DEB_FILE"
echo "Vivaldi Web Browser is installed"
