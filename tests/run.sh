#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/checks.XXXXXX")"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
trap 'rm -rf "$ROMA_TEST_HOME"' EXIT
godot --headless --resolution 1280x720 --fixed-fps 60 -s tests/run.gd
godot --headless --resolution 1280x720 --fixed-fps 60 -s tests/run.gd -- service
for action in write read; do
    godot --headless --resolution 1280x720 --fixed-fps 60 -s tests/restart.gd -- "$action"
done
for action in write read; do
    godot --headless --resolution 1280x720 --fixed-fps 60 -s tests/service.gd -- "$action"
done
godot --headless --resolution 1280x720 -s tests/diagnostics.gd
godot --headless --resolution 1280x720 --fixed-fps 60 -s tests/mechanics.gd
godot --headless --fixed-fps 60 -s tests/stride.gd
godot --headless -s tests/wardrobe.gd
godot --headless --fixed-fps 60 -s tests/combat.gd
godot --headless --fixed-fps 60 -s tests/trade.gd
godot --headless --fixed-fps 60 -s tests/helm.gd
godot --headless --fixed-fps 60 -s tests/director.gd
for way in hist alt; do
    godot --headless --resolution 1280x720 --fixed-fps 60 -s tests/run.gd -- "$way"
    godot --headless --resolution 1280x720 --fixed-fps 60 -s tests/tour.gd -- "$way"
done
