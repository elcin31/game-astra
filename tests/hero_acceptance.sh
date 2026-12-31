#!/usr/bin/env bash
# Exit 0 means the assertions passed. Exit 1 is an unmet gameplay criterion.
# Exit 2 identifies invalid inputs, script errors or an incomplete run.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/hero.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
for f in run civic_input harbour_menu hero_acceptance;do
    sed "s@res://tests/@$work/@g" "$project/tests/$f.gd" >"$f.gd"
done
export ROMA_TEST_HOME="$work/data"
export XDG_DATA_HOME="$ROMA_TEST_HOME"
userdir="$ROMA_TEST_HOME/godot/app_userdata/ROMA - Fall of the Republic"
mkdir -p "$userdir"
source_slot="$project/docs/results099/wine/init/roma_history_1"
cp "$source_slot" "$userdir/"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
sha256sum ROMA.exe "$source_slot"
result=0
for phase in enter restore;do
    rc=0
    timeout 90 godot --headless --audio-driver Dummy --fixed-fps 60 --main-pack "$work/ROMA.exe" --script "$work/hero_acceptance.gd" -- "$phase" >qa.log 2>&1 || rc=$?
    cat qa.log
    grep -Eq "^ACCEPTANCE $phase discrepancies=.* input_errors=0$" qa.log || exit 2
    if grep -Eq 'ERROR:|^FAIL|leaked at exit' qa.log || ((rc>1));then exit 2;fi
    if ((rc));then result=1;fi
    cmp "$userdir/roma_history_1" "$source_slot" || exit 2
done
exit "$result"
