#!/bin/bash
# Compilation universelle hors ligne, avec les outils de développement d'Apple et Python 3.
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
# Inclure la variante sans serveur, avec la bibliothèque comme point d’entrée.
# Un fragment de fichier local peut être perdu quand LaunchServices ouvre HTML.
python3 -B -I PC/assembler.py
version=$(/usr/bin/plutil -extract CFBundleShortVersionString raw -o - Ressources/Info.plist)
python3 -B -I - "Raccord-$version-Portable.html" PC/tube.html "$app/Contents/Resources" <<'PYTHON'
from pathlib import Path
import re, sys
library, indicator, target = map(Path, sys.argv[1:])
html = library.read_bytes()
tube = indicator.read_bytes()
policy = b"default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; connect-src 'none'; base-uri 'none'; form-action 'none'; object-src 'none'"
meta = b'<meta http-equiv="Content-Security-Policy" content="' + policy + b'">'
for document in (html, tube):
    if meta not in document.partition(b'</head>')[0]:
        raise SystemExit("Une ressource intégrée ne respecte pas la politique hors ligne.")
if b"data-bibliotheque=" in html.split(b"<body", 1)[-1].split(b">", 1)[0]:
    raise SystemExit("Vérifie la version autonome de la bibliothèque.")
page, count = re.subn(br'<body(?=[ >])', b'<body data-bibliotheque="1"', html, count=1)
if count != 1:
    raise SystemExit("La page autonome doit contenir un élément body.")
(target / "Bibliotheque.html").write_bytes(page)
(target / "Tube.html").write_bytes(tube)
PYTHON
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
