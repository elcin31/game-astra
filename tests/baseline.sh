#!/bin/bash
# Benchmark the tagged game with the 0.2 timing and scene setup code.
# Only the disposable copy of the test harness is adapted to the old API.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=$(mktemp -d "$PWD/build/baseline.XXXXXX")
git archive v0.1.0 art world game ui characters tests project.godot | tar -xf - -C "$dest"
mkdir -p "$dest/build"
touch "$dest/build/.gdignore"
cp tests/{fire.gd,fire.tscn,battle.gd,battle40.tscn,camp.gd,camp.tscn,overhaul.sh,formation.gd,compare.gd} "$dest/tests/"
sed -i '/ai.index_units(units)/d;s/ai.local_foes(i, foes) if .* else foes,/foes,/' "$dest/tests/battle.gd"
sed -i 's/mission.roster + mission.crowd.residents/mission.roster/' "$dest/tests/camp.gd"
sed -i '/elif fire.has_method/,/fire.smoke.visible/d' "$dest/tests/fire.gd"
echo "Input copy in $dest"
godot --path "$dest" --headless --import
bash "$dest/tests/overhaul.sh" off one six light shadow forum camp battle battle40
echo "Measurements in $dest/build/ab"
