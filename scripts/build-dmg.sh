#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
APP_NAME="EthernetBar"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ROOT/Resources/Info.plist")"
APP_DIR="$ROOT/dist/$APP_NAME.app"
DMG_DIR="$ROOT/.build/dmg"
DMG_PATH="$ROOT/dist/$APP_NAME-$VERSION-universal.dmg"

"$ROOT/scripts/build-app.sh"

rm -rf "$DMG_DIR"
mkdir -p "$DMG_DIR"
ditto "$APP_DIR" "$DMG_DIR/$APP_NAME.app"
ln -s /Applications "$DMG_DIR/Applications"

rm -f "$DMG_PATH"
hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$DMG_DIR" \
    -ov \
    -format UDZO \
    -imagekey zlib-level=9 \
    "$DMG_PATH"

echo "$DMG_PATH"
