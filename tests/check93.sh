#!/usr/bin/env bash
# Run focused checks against actual exported assets, including terminal choices.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
work=$(mktemp -d "${TMPDIR:-$project/build}/check93.XXXXXX")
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
for name in run reenter consequences screen civic_input naval_budget; do
    sed "s@res://tests/run.gd@$work/run.gd@g" "$project/tests/$name.gd" >"$name.gd"
done
test_driver() {
    local driver=$1
    shift
    echo "$pack $driver $*"
    local status=0
    timeout 600 godot --headless --audio-driver Dummy --main-pack "$work/$pack" --resolution 1280x720 \
        --fixed-fps "${simulation_fps:-60}" --script "$driver.gd" -- "$@" >qa.log 2>&1 || status=$?
    cat qa.log
    if grep -Eq '(^| )ERROR:|^FAIL[: ]' qa.log; then return 1; fi
    return "$status"
}
for pack in android.zip ROMA.exe; do
    export XDG_DATA_HOME="$work/data-$pack"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    mkdir -p "$ROMA_TEST_HOME"
    test_driver "$work/consequences"
    test_driver "$work/screen"
    test_driver "$work/naval_budget"
    simulation_fps=30 test_driver "$work/civic_input"
    if [[ $pack == android.zip ]]; then
        test_driver "$work/run" alt
        for line in 'alt east' 'alt admit republic' 'alt pompey' 'alt east relief' 'alt admit republic relief' 'alt pompey relief'; do
            read -ra choices <<< "$line"
            test_driver "$project/tests/tour" "${choices[@]}"
            test_driver "$work/reenter" alt
            if [[ ${ROMA_AUDIT_OFFICES:-0} == 1 ]]; then
                bash "$project/tests/offices.sh" "$dest" "$ROMA_TEST_HOME" "$pack" alt
            fi
        done
    fi
done
