#!/bin/bash
# Construction locale, sans installation ni accès à des services externes.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .build
export TMPDIR="$PWD/.build/"
app=".build/Raccord.app"
helper="$app/Contents/XPCServices/Moteur.xpc"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$helper/Contents/MacOS"
flags=(-swift-version 5 -target arm64-apple-macosx14.0 -module-cache-path "$PWD/.build/CacheHost" -O -whole-module-optimization -warnings-as-errors)
/usr/bin/plutil -lint Ressources/*.plist Ressources/*.entitlements
/bin/cp Ressources/Info.plist "$app/Contents/"
/bin/cp Ressources/Moteur.plist "$helper/Contents/Info.plist"
/bin/cp Ressources/Raccord.icns "$app/Contents/Resources/"
/usr/bin/swiftc "${flags[@]}" Partage/*.swift Moteur/*.swift -o "$helper/Contents/MacOS/Moteur"
/usr/bin/swiftc "${flags[@]}" Partage/*.swift Sources/*.swift -lz -o "$app/Contents/MacOS/Raccord"
/usr/bin/codesign --force --sign - --timestamp=none --entitlements Ressources/Moteur.entitlements "$helper"
/usr/bin/codesign --force --sign - --timestamp=none --entitlements Ressources/Raccord.entitlements "$app"
/usr/bin/codesign --verify --deep --strict --verbose=2 "$app"
echo "Compilation terminée dans .build/Raccord.app"
