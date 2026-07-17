#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
APP_DIR="$ROOT/dist/EthernetBar.app"
ARCHITECTURES=(arm64 x86_64)
export CLANG_MODULE_CACHE_PATH="$ROOT/.build/ModuleCache"
export SWIFTPM_MODULECACHE_OVERRIDE="$ROOT/.build/ModuleCache"

cd "$ROOT"
mkdir -p "$ROOT/.build/ModuleCache" "$ROOT/.build/app"
for ARCH in $ARCHITECTURES; do
    ARCH_DIR="$ROOT/.build/app/$ARCH"
    mkdir -p "$ARCH_DIR"
    xcrun clang \
        -target "$ARCH-apple-macosx13.0" \
        -c "$ROOT/Sources/CEthernetLink/CEthernetLink.c" \
        -I "$ROOT/Sources/CEthernetLink/include" \
        -o "$ARCH_DIR/CEthernetLink.o"
    xcrun swiftc \
        -parse-as-library \
        -O \
        -target "$ARCH-apple-macosx13.0" \
        -module-cache-path "$ROOT/.build/ModuleCache-$ARCH" \
        -import-objc-header "$ROOT/Sources/CEthernetLink/include/CEthernetLink.h" \
        "$ROOT"/Sources/EthernetBar/*.swift \
        "$ARCH_DIR/CEthernetLink.o" \
        -framework SystemConfiguration \
        -framework ServiceManagement \
        -o "$ARCH_DIR/EthernetBar"
done

xcrun lipo -create \
    "$ROOT/.build/app/arm64/EthernetBar" \
    "$ROOT/.build/app/x86_64/EthernetBar" \
    -output "$ROOT/.build/app/EthernetBar"

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$ROOT/.build/app/EthernetBar" "$APP_DIR/Contents/MacOS/EthernetBar"
cp "$ROOT/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$ROOT/Resources/EthernetBar.icns" "$APP_DIR/Contents/Resources/EthernetBar.icns"
for LOCALIZATION in "$ROOT"/Sources/EthernetBar/Resources/*.lproj; do
    cp -R "$LOCALIZATION" "$APP_DIR/Contents/Resources/"
done
codesign --force --deep --sign - "$APP_DIR"

echo "$APP_DIR"
