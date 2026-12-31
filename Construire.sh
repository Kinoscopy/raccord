#!/bin/bash
# Compilation universelle hors ligne, avec les outils de développement d'Apple.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .build
export TMPDIR="$PWD/.build/"
app=".build/Raccord.app"
helper="$app/Contents/XPCServices/Moteur.xpc"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$helper/Contents/MacOS"
/usr/bin/plutil -lint Ressources/*.plist Ressources/*.entitlements
/bin/cp Ressources/Info.plist "$app/Contents/"
/bin/cp Ressources/Moteur.plist "$helper/Contents/Info.plist"
/bin/cp Ressources/Raccord.icns "$app/Contents/Resources/"
for arch in arm64 x86_64; do
    out=".build/$arch"
    mkdir -p "$out"
    flags=(-swift-version 5 -target "$arch-apple-macosx14.0" -module-cache-path "$PWD/$out/Cache" -O -whole-module-optimization -warnings-as-errors)
    /usr/bin/swiftc "${flags[@]}" Partage/*.swift Moteur/*.swift -o "$out/Moteur"
    /usr/bin/swiftc "${flags[@]}" Partage/*.swift Sources/*.swift -lz -o "$out/Raccord"
done
for name in Moteur Raccord; do
    if [[ "$name" == Moteur ]]; then target="$helper"; else target="$app"; fi
    binary="$target/Contents/MacOS/$name"
    /usr/bin/lipo -create ".build/arm64/$name" ".build/x86_64/$name" -output "$binary"
    /usr/bin/lipo "$binary" -verify_arch arm64
    /usr/bin/lipo "$binary" -verify_arch x86_64
    /usr/bin/codesign --force --sign - --timestamp=none --entitlements "Ressources/$name.entitlements" "$target"
done
/usr/bin/codesign --verify --deep --strict --all-architectures --verbose=2 "$app"
echo "Compilation universelle terminée dans .build/Raccord.app"
