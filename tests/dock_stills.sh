#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/dock.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
sha256sum "$dest/ROMA.apk"
python3 - "$dest/ROMA.apk" <<'PY'
from zipfile import ZipFile
import sys
with ZipFile(sys.argv[1]) as z, ZipFile("mobile.zip","w") as out:
    for f in z.namelist():
        if f.startswith('assets/') and not f.endswith('/'):
            out.writestr(f[7:],z.read(f))
PY
export XDG_DATA_HOME="$work/data"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
export ROMA_FRAMES="${ROMA_FRAMES:-$project/build/stills98}"
mkdir -p "$XDG_DATA_HOME" "$ROMA_FRAMES"
sed "s@res://tests/run.gd@$project/tests/run.gd@g" "$project/tests/dock_stills.gd" >driver.gd
godot --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 12 --audio-driver Dummy \
    --main-pack "$work/mobile.zip" --script "$work/driver.gd" 2>&1 | tee dock.log
grep -q '^DOCK 7 FAILED 0$' dock.log
if grep -Eq 'ERROR:|^FAIL|leaked at exit' dock.log; then exit 1; fi
