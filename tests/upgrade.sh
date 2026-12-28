#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=$(mktemp -d "${TMPDIR:-$PWD/build}/upgrade.XXXXXX")
for tag in v0.1.0 v0.2.0; do
    mkdir -p "$dest/$tag"
    git archive "$tag" art characters game ui world tests project.godot | tar -xf - -C "$dest/$tag"
    export XDG_DATA_HOME="$dest/data$tag"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    godot --headless --path "$dest/$tag" --import > "$dest/$tag.import.log" 2>&1
    driver=restart
    if [[ $tag == v0.2.0 ]]; then driver=service; fi
    godot --path "$dest/$tag" --headless --fixed-fps 60 -s "tests/$driver.gd" -- write
    find "$XDG_DATA_HOME" -type f -name 'roma_[0-3]' -exec sha256sum {} + > "$dest/$tag.sums"
    test -s "$dest/$tag.sums"
    godot --headless --fixed-fps 60 -s "tests/$driver.gd" -- read
    sha256sum -c "$dest/$tag.sums"
done
