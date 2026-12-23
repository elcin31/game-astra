#!/bin/bash
# Reproducible local distribution. Set GODOT_ANDROID_KEYSTORE_RELEASE_* for other keys.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
godot --headless --import
if [[ -z "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-}" ]]; then
    export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${XDG_DATA_HOME:-$HOME/.local/share}/godot/keystores/debug.keystore"
    export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
    export GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey
    echo "Using the Godot development certificate for sideload testing."
fi
godot --headless --export-release Android build/ROMA.apk
godot --headless --export-release Windows build/ROMA.exe
(cd build && zip -q -9 ROMA-Windows-x64.zip ROMA.exe && sha256sum ROMA.apk ROMA-Windows-x64.zip >SHA256SUMS)
