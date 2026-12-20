#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."

APP_NAME="Frutiger Calc"
BUILD_DIR="build"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
ICON_PNG="$BUILD_DIR/AppIcon.png"
ICONSET_DIR="$BUILD_DIR/AppIcon.iconset"

build_release_binary() {
    swift build -c release --product CalculatorApp
}

assemble_bundle_folders() {
    rm -rf "$APP_DIR"

    mkdir -p "$APP_DIR/Contents/MacOS"
    mkdir -p "$APP_DIR/Contents/Resources"

    cp ".build/release/CalculatorApp" "$APP_DIR/Contents/MacOS/$APP_NAME"
}

read_plain_version() {
    full_version="$(sh Scripts/generate_version.sh)"
    unprefixed_version="${full_version#v}"

    PLAIN_VERSION="${unprefixed_version%%-*}"
}

write_info_plist() {
    cat > "$APP_DIR/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.example.FrutigerCalc</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$PLAIN_VERSION</string>
    <key>LSMinimumSystemVersion</key>
    <string>26.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST
}

make_icon_file() {
    swift Scripts/draw_icon.swift "$ICON_PNG"

    rm -rf "$ICONSET_DIR"
    mkdir -p "$ICONSET_DIR"

    for points in 16 32 128 256 512; do
        retina_pixels=$((points * 2))
        plain_file="$ICONSET_DIR/icon_${points}x${points}.png"
        retina_file="$ICONSET_DIR/icon_${points}x${points}@2x.png"

        sips -z "$points" "$points" "$ICON_PNG" --out "$plain_file" > /dev/null
        sips -z "$retina_pixels" "$retina_pixels" "$ICON_PNG" --out "$retina_file" > /dev/null
    done

    iconutil -c icns "$ICONSET_DIR" -o "$APP_DIR/Contents/Resources/AppIcon.icns"
}

sign_bundle() {
    codesign --force --sign - "$APP_DIR"
}

read_plain_version
build_release_binary
assemble_bundle_folders
write_info_plist
make_icon_file
sign_bundle
