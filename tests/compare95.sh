#!/usr/bin/env bash
# Interleave the same two scenes without running any two games at once.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
out=$(mktemp -d "$project/build/comparison95.XXXXXX")
scratch=$(mktemp -d "${TMPDIR:-$project/build}/pair.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
echo "Reports: $out"
export LP_NUM_THREADS=2
old=v0.9.4
new=0f9791d
git diff --exit-code "$old" "$new" -- tests/scenarios.gd tests/battle.gd tests/{battle,forum}.tscn game/diagnostics/battle.gd
for ref in "$old" "$new"; do
    mkdir -p "$scratch/$ref" "$scratch/data-$ref"
    git rev-parse "$ref^{commit}"
    git archive "$ref" project.godot art characters game tests ui world |tar -xf - -C "$scratch/$ref"
    export XDG_DATA_HOME="$scratch/data-$ref" ROMA_TEST_HOME="$scratch/data-$ref"
    godot --headless --path "$scratch/$ref" --import >"$scratch/$ref.import" 2>&1
    if grep 'ERROR:' "$scratch/$ref.import"; then exit 1; fi
done
measure() {
    local ref=$1 scene=$2 lap=$3
    local name="$scene-$lap-$ref"
    export XDG_DATA_HOME="$scratch/data-$ref" ROMA_TEST_HOME="$scratch/data-$ref"
    timeout 240 godot --path "$scratch/$ref" --rendering-method mobile --rendering-driver vulkan \
        --audio-driver Dummy --resolution 640x360 "tests/$scene.tscn" -- 30 >"$out/$name.log" 2>&1
    if grep 'ERROR:' "$out/$name.log"; then exit 1; fi
    grep '^{' "$out/$name.log"
}
measure "$old" battle 1
measure "$new" battle 1
measure "$new" forum 1
measure "$old" forum 1
measure "$new" battle 2
measure "$old" battle 2
python3 - "$out" <<'PY'
import json
from pathlib import Path
import sys
results = {}
for path in sorted(Path(sys.argv[1]).glob("*.log")):
    row, = (json.loads(s) for s in path.read_text().splitlines() if s.startswith("{"))
    scene, lap, ref = path.stem.split("-")
    if (row["scene"] != f"res://tests/{scene}.tscn" or row["seconds"] < 30 or
            row["version"] != ("0.9.4" if ref == "v0.9.4" else "0.9.5") or
            row["max_draws"] <= 0 or row["renderer"] != "mobile"):
        sys.exit(f"Invalid measurement {path}")
    results[path.stem] = row
if len(results) != 6:
    sys.exit("Missing run")
Path(sys.argv[1], "pairs.json").write_text(json.dumps(results, indent=2) + "\n")
PY
