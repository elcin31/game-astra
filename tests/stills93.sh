#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
work=$(mktemp -d "$project/build/stills.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
export XDG_DATA_HOME="$work/data"
export ROMA_TEST_HOME="$XDG_DATA_HOME" ROMA_FRAMES="$project/build/stills93"
mkdir -p "$XDG_DATA_HOME" "$ROMA_FRAMES"
godot --rendering-method gl_compatibility --resolution 1152x648 --fixed-fps 12 --audio-driver Dummy \
    --main-pack "$work/ROMA.exe" --script "$project/tests/frames93.gd"
