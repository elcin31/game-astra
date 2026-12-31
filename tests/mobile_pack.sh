#!/usr/bin/env bash
# Host-side Vulkan correctness & sampling only. Do not equate this with a phone.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
seconds=${2:-30}
[[ $seconds =~ ^[1-9][0-9]*$ ]] || exit 2
work=$(mktemp -d "${TMPDIR:-$project/build}/mobile99.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
export XDG_DATA_HOME="$work/data"
mkdir -p "$XDG_DATA_HOME"
sha256sum "$dest/ROMA.apk"
python3 - "$dest/ROMA.apk" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as apk, zipfile.ZipFile("android.zip","w") as out:
    for name in apk.namelist():
        if name.startswith("assets/") and not name.endswith("/"):
            out.writestr(name[7:], apk.read(name))
    assert "game/diagnostics/battle.gdc" in out.namelist()
PY
sed 's@res://tests/battle.gd@res://game/diagnostics/battle.gd@' "$project/tests/scenarios.gd" >scenarios.gd
cat >driver.gd <<GD
extends SceneTree
func _initialize():
    var route=OS.get_cmdline_user_args()[1]
    var target
    if route=="battle":
        target=preload("res://game/diagnostics/battle.tscn").instantiate()
    else:
        target=preload("$work/scenarios.gd").new()
        target.route=route
    root.add_child.call_deferred(target)
GD
for route in forum battle forest night sailing travel; do
    echo "SCENE $route"
    timeout "$((seconds+240))" godot --rendering-method mobile --rendering-driver vulkan --audio-driver Dummy --resolution 640x360 --main-pack "$work/android.zip" --script "$work/driver.gd" -- "$seconds" "$route" "$seconds" 2>&1 | tee output.log
    if grep -Eq 'ERROR:|^FAIL|leaked at exit' output.log; then exit 1;fi
    python3 - "$seconds" <<'PY'
import json,sys
data=[json.loads(line) for line in open("output.log") if line.startswith('{"')][-1]
assert (data["renderer"]=="mobile" and data["seconds"]>=int(sys.argv[1])
        and data["frames"]>1 and data["max_draws"]>0 and data["rendered_max"]>0)
PY
done
