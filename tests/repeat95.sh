#!/usr/bin/env bash
# Reopen the alternative campaign from two separate Godot processes. Each
# invocation gets a distinct test profile even when two starts overlap.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/repeat.XXXXXX")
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
sha256sum "$dest/ROMA.apk" ROMA.exe
sed "s@res://tests/run.gd@$project/tests/run.gd@g" "$project/tests/relics.gd" >relics.gd
execute() (
    local pack=$1 id=$2 script=$3
    shift 3
    export XDG_DATA_HOME="$work/data-$id-$pack"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    mkdir "$XDG_DATA_HOME"
    echo "RUN $id $pack $*"
    local status=0
    timeout 480 godot --headless --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 \
        --main-pack "$work/$pack" --script "$script" -- "$@" >"$id-$pack.log" 2>&1 || status=$?
    cat "$id-$pack.log"
    if grep -Eq 'ERROR:|^FAIL[: ]|leaked at exit|signal [0-9]' "$id-$pack.log"; then exit 1; fi
    grep -Eq '^(RELICS|COMMANDER CHECKS) [0-9]+ FAILED 0$' "$id-$pack.log" || exit 1
    exit "$status"
)
for pack in android.zip ROMA.exe; do execute "$pack" audit "$work/relics.gd"; done
for round in $(seq 1 "${2:-4}"); do
    execute android.zip "$round" "$project/tests/run.gd" alt >android.log & first=$!
    execute ROMA.exe "$round" "$project/tests/run.gd" alt >windows.log & second=$!
    status=0
    wait "$first" || status=$?
    wait "$second" || status=$?
    cat android.log windows.log
    if [[ $status != 0 ]]; then exit "$status"; fi
done
