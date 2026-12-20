#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."

APP_NAME="Frutiger Calc"
DMG_NAME="FrutigerCalc"
BUILD_DIR="build"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
STAGING_DIR="$BUILD_DIR/dmg-staging"

stage_app_folder() {
    rm -rf "$STAGING_DIR"
    mkdir -p "$STAGING_DIR"

    ditto "$APP_DIR" "$STAGING_DIR/$APP_NAME.app"
}

create_disk_image() {
    rm -f "$DMG_FILE"

    create-dmg \
        --skip-jenkins \
        --volname "$APP_NAME" \
        --app-drop-link 450 200 \
        "$DMG_FILE" \
        "$STAGING_DIR"
}

remove_staging_folder() {
    rm -rf "$STAGING_DIR"
}

VERSION="$(sh Scripts/generate_version.sh)"
DMG_FILE="$BUILD_DIR/$DMG_NAME-$VERSION.dmg"

stage_app_folder
create_disk_image
remove_staging_folder
