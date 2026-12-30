#!/usr/bin/env bash
# $2 is the *test* XDG_DATA_HOME produced by tour.gd, not a live profile.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:?distribution}")
fixtures=$(realpath "${2:?test archive folder}")
target=${3:?android.zip or ROMA.exe}
shift 3
work=$(mktemp -d "${TMPDIR:-$project/build}/offices.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
if [[ $target == ROMA.exe ]]; then
    unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
elif [[ $target == android.zip ]];then
    python3 - "$dest/ROMA.apk" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as apk, zipfile.ZipFile("android.zip","w") as out:
    for name in apk.namelist():
        if name.startswith("assets/") and not name.endswith("/"):
            out.writestr(name[7:], apk.read(name))
PY
else
    exit 2
fi
for f in run civic_input harbour_menu offices; do
    sed "s@res://tests/@$work/@g" "$project/tests/$f.gd" >"$f.gd"
done
cp -R "$fixtures" data
export XDG_DATA_HOME="$work/data"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
echo "Checking $target $*"
timeout 450 godot --headless --audio-driver Dummy --fixed-fps 60 --main-pack "$work/$target" --script "$work/offices.gd" -- "${@:?hist or alt}" 2>&1 |tee report
grep -Eq '^OFFICES [1-9][0-9]* FAILED 0$' report
if grep -Eq 'ERROR:|^FAIL|leaked at exit' report;then exit 1;fi
