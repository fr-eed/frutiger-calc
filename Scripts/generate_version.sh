#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."

VERSION_FILE="Sources/CalculatorApp/version.swift"

find_exact_tag() {
    git describe --tags --match 'v*' --exact-match HEAD 2> /dev/null || true
}

find_last_tag() {
    git describe --tags --match 'v*' --abbrev=0 2> /dev/null || true
}

read_short_hash() {
    git rev-parse --short=8 HEAD
}

resolve_version() {
    exact_tag="$(find_exact_tag)"

    if [ -n "$exact_tag" ]; then
        echo "$exact_tag"
        return
    fi

    last_tag="$(find_last_tag)"

    if [ -z "$last_tag" ]; then
        echo "error: no release tag found, tag a commit like v1.0.0 first" >&2
        exit 1
    fi

    short_hash="$(read_short_hash)"

    echo "$last_tag-$short_hash"
}

write_version_file() {
    echo "let appVersion = \"$1\"" > "$VERSION_FILE"
}

VERSION="$(resolve_version)"

write_version_file "$VERSION"

echo "$VERSION"
