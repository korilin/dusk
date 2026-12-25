#!/bin/sh
set -eu
cd "$(dirname "$0")"

# Rainbow Mates Local Signing. Never fall back to an ad hoc signature.
identity=328118DD184E4A1239192A4ED2839894EC134786
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
app="$work/DisplaySleepMenu.app"
plutil -lint Info.plist
mkdir -p "$app/Contents/MacOS"
swiftc -swift-version 6 -target arm64-apple-macosx14.0 main.swift -o "$app/Contents/MacOS/DisplaySleepMenu"
cp Info.plist "$app/Contents/"
codesign --force --sign "$identity" --timestamp=none "$app"
codesign --verify --strict --verbose=2 "$app"

mkdir -p "$HOME/Applications"
installed="$HOME/Applications/DisplaySleepMenu.app"
if [ -d "$installed" ]; then
    pkill -f "^$installed/Contents/MacOS/DisplaySleepMenu$" || true
fi
ditto "$app" "$installed"
codesign --verify --strict "$installed"
open "$installed"
