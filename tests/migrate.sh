#!/bin/bash
# Argument: an imported copy of the v0.1.0 project. No player saves are used.
set -eu
cd "$(dirname "$0")/.."
old=$(realpath "$1")
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/checks.XXXXXX")"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
trap 'rm -rf "$ROMA_TEST_HOME"' EXIT
godot --path "$old" --headless --resolution 1280x720 --fixed-fps 60 -s tests/restart.gd -- write
godot --headless --resolution 1280x720 --fixed-fps 60 -s tests/restart.gd -- read
