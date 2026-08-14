#!/bin/bash
# Build the native HEIC2JPG.app (Swift + ImageIO, no third-party dependencies).
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME=HEIC2JPG
BUILD_DIR=build
APP="$BUILD_DIR/$APP_NAME.app"

rm -rf "$BUILD_DIR"
mkdir -p "$APP/Contents/MacOS"

swiftc -O -swift-version 5 \
    -module-cache-path "$BUILD_DIR/.modcache" \
    -o "$APP/Contents/MacOS/$APP_NAME" \
    Sources/main.swift \
    Sources/AppDelegate.swift \
    Sources/ServiceProvider.swift \
    Sources/Converter.swift \
    Sources/Notifier.swift

cp Sources/Info.plist "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

# Ad-hoc signature (required by modern macOS even for local tools).
codesign --force --sign - "$APP" >/dev/null

echo "Built: $(pwd)/$APP"
