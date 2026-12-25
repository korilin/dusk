#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p Assets .build/Dusk.iconset
swift scripts/icons.swift .build/Dusk.iconset
iconutil -c icns .build/Dusk.iconset -o Assets/Dusk.icns
cp .build/Dusk.iconset/icon_256x256.png Assets/Dusk.png
