#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
APP_DIR="$ROOT/dist/EthernetBar.app"
export CLANG_MODULE_CACHE_PATH="$ROOT/.build/ModuleCache"
export SWIFTPM_MODULECACHE_OVERRIDE="$ROOT/.build/ModuleCache"

cd "$ROOT"
mkdir -p "$ROOT/.build/ModuleCache" "$ROOT/.build/app"
xcrun clang \
    -c "$ROOT/Sources/CEthernetLink/CEthernetLink.c" \
    -I "$ROOT/Sources/CEthernetLink/include" \
    -mmacosx-version-min=13.0 \
    -o "$ROOT/.build/app/CEthernetLink.o"
xcrun swiftc \
    -parse-as-library \
    -O \
    -target "$(uname -m)-apple-macosx13.0" \
    -module-cache-path "$ROOT/.build/ModuleCache" \
    -import-objc-header "$ROOT/Sources/CEthernetLink/include/CEthernetLink.h" \
    "$ROOT"/Sources/EthernetBar/*.swift \
    "$ROOT/.build/app/CEthernetLink.o" \
    -framework SystemConfiguration \
    -framework ServiceManagement \
    -o "$ROOT/.build/app/EthernetBar"

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$ROOT/.build/app/EthernetBar" "$APP_DIR/Contents/MacOS/EthernetBar"
cp "$ROOT/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$ROOT/Resources/EthernetBar.icns" "$APP_DIR/Contents/Resources/EthernetBar.icns"
codesign --force --deep --sign - "$APP_DIR"

echo "$APP_DIR"
