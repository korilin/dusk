#!/bin/sh
set -eu
cd "$(dirname "$0")"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
app="$work/Dusk.app"
plutil -lint Info.plist
mkdir -p "$app/Contents/MacOS"
swiftc -swift-version 6 -target arm64-apple-macosx14.0 main.swift -o "$app/Contents/MacOS/Dusk"
mkdir -p "$app/Contents/Resources"
cp Assets/Dusk.icns Assets/DuskTemplate*.png "$app/Contents/Resources/"
cp Info.plist "$app/Contents/"
if [ "${1:-}" = "--compile-only" ]; then
    mkdir -p dist
    ditto "$app" dist/Dusk.app
    exit 0
fi
./scripts/sign-app.sh "$app"
codesign --verify --strict --verbose=2 "$app"

mkdir -p "$HOME/Applications"
installed="$HOME/Applications/Dusk.app"
if [ -d "$installed" ]; then
    pkill -f "^$installed/Contents/MacOS/Dusk$" || true
fi
ditto "$app" "$installed"
codesign --verify --strict "$installed"
open "$installed"
