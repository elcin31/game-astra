#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d "${TMPDIR:-$PWD/build}/gallery.XXXXXX")
trap 'rm -rf "$work"' EXIT
export XDG_DATA_HOME="$work/data"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
export ROMA_FRAMES="${ROMA_FRAMES:-$PWD/build/stills94}"
mkdir -p "$XDG_DATA_HOME" "$ROMA_FRAMES"
unzip -qo "${1:-build}/ROMA-Windows-x64.zip" ROMA.exe -d "$work"
godot --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 15 --audio-driver Dummy \
    --main-pack "$work/ROMA.exe" --script "$PWD/tests/gallery94.gd" -- "${2:-gallery}"
