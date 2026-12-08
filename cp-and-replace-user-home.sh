#!/bin/bash

[ -z "$1" ] && { echo "Usage: $0 <src> <dst>"; exit 1; }
[ -z "$2" ] && { echo "Usage: $0 <src> <dst>"; exit 1; }
[ "$1" = "$2" ] && { echo "Usage: $0 <src> <dst>"; exit 1; }
[ ! -f "$1" ] && { echo "Usage: $0 <src> <dst>"; exit 1; }

mkdir -p "$(dirname "$2")"
sed "s|/home/willy|$HOME|g" "$1" > "$2"
