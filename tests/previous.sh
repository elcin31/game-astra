#!/bin/bash
# Keep the original save set intact for verification and resumption tests.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=$(mktemp -d "$PWD/build/previous.XXXXXX")
echo "$dest"
mkdir -p "$dest/source"
git archive v0.9.1 art characters game ui world tests project.godot | tar -xf - -C "$dest/source"
export XDG_DATA_HOME="$dest/data" ROMA_TEST_HOME="$dest/data"
godot --headless --path "$dest/source" --import >"$dest/import.log" 2>&1
old() {
    godot --path "$dest/source" --headless --resolution 1280x720 --fixed-fps 60 -s "tests/$1.gd" -- "$2"
}
old service write
for mode in hist alt; do
    old run "$mode"
    old tour "$mode"
done
find "$XDG_DATA_HOME" -type f -name 'roma_*' -exec sha256sum {} + > "$dest/original.sums"
test -s "$dest/original.sums"
godot --headless --fixed-fps 60 -s tests/migrate.gd -- 4
sha256sum -c "$dest/original.sums"
