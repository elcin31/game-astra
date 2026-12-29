#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
work=$(mktemp -d "${TMPDIR:-$project/build}/registry.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
python3 - "$dest/ROMA.apk" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as apk, zipfile.ZipFile("android.zip","w") as out:
    for name in apk.namelist():
        if name.startswith("assets/") and not name.endswith("/"):
            out.writestr(name[7:], apk.read(name))
PY
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
for pack in android.zip ROMA.exe; do
    echo "$pack"
    export XDG_DATA_HOME="$work/data-$pack"
    mkdir -p "$XDG_DATA_HOME"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    sed "s@res://tests/run.gd@$project/tests/run.gd@g" "$project/tests/registry.gd" >driver.gd
    timeout 240 godot --headless --audio-driver Dummy --fixed-fps 60 --main-pack "$work/$pack" --script "$work/driver.gd" 2>&1 | tee results.log
    grep -Eq '^REGISTRY [0-9]+ FAILED 0$' results.log
    if grep -Eq 'ERROR:|^FAIL |leaked at exit' results.log; then exit 1; fi
done
