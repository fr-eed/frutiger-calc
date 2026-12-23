#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."

full_version="$(sh Scripts/generate_version.sh)"
unprefixed_version="${full_version#v}"
plain_version="${unprefixed_version%%-*}"

echo "$plain_version"
