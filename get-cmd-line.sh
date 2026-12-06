#!/bin/bash

awk '{sub(/#.*/, ""); gsub(/^[[:space:]]+|[[:space:]]+$/, ""); if ($0 != "") {print; exit}}' "$1" 2>/dev/null
