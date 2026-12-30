#!/bin/bash
# Compila o ClickFix só com as Command Line Tools e gera ClickFix.dmg.
set -euo pipefail
cd "$(dirname "$0")"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Library/Developer/CommandLineTools}"

APP=build/ClickFix.app
rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/AppIcon.iconset

swiftc -O -swift-version 6 -warnings-as-errors -target "$(uname -m)-apple-macosx15.0" \
  Sources/*.swift -o "$APP/Contents/MacOS/ClickFix"

swiftc Resources/make-icon.swift -o build/make-icon
build/make-icon build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
cp Resources/Info.plist "$APP/Contents/Info.plist"

# Assinatura local (ad hoc): basta para este Mac, sem conta de desenvolvedor.
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

mkdir build/dmg
cp -R "$APP" build/dmg/
ln -s /Applications build/dmg/Applications
hdiutil create -volname ClickFix -srcfolder build/dmg -fs HFS+ -format UDZO -ov -quiet ClickFix.dmg
hdiutil verify -quiet ClickFix.dmg
echo "Pronto: $PWD/ClickFix.dmg"
