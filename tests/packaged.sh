#!/usr/bin/env bash
# Run external Godot drivers against only the compiled scripts and resources shipped to players.
# The editor runs on the host. This does not start Android, its GPU driver or Windows.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/packed.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
python3 - "$dest" <<'PY'
from pathlib import Path
import sys, zipfile
base=Path(sys.argv[1])
with zipfile.ZipFile(base/"ROMA.apk") as apk, zipfile.ZipFile("android.zip","w") as out:
    for name in apk.namelist():
        if name.startswith("assets/") and not name.endswith("/"):
            out.writestr(name[7:], apk.read(name))
    for name in ["project.binary", "game/annals.gdc", "game/hearing.gdc"]:
        assert name in out.namelist(), name
with zipfile.ZipFile(base/"ROMA-Windows-x64.zip") as windows:
    windows.extract("ROMA.exe")
PY
cat >check.gd <<'GD'
extends SceneTree
func _initialize():
    var version = ProjectSettings.get_setting("application/config/version")
    print("PACKED ", version, " ", OS.get_name(), " editor ", OS.has_feature("editor"))
    var data=DirAccess.get_files_at("res://game")
    quit(int(not "command.gdc" in data or "command.gd" in data or FileAccess.file_exists("res://tests/run.gd")))
GD
execute() {
    local driver=$1
    shift
    local status=0
    timeout 600 godot --headless --audio-driver Dummy --main-pack "$work/$pack" --resolution 1280x720 --fixed-fps 60 --script "$work/$driver.gd" -- "$@" >qa.log 2>&1 || status=$?
    cat qa.log
    if grep -Eq '(^| )ERROR:|^FAIL[: ]' qa.log; then return 1; fi
    return "$status"
}
for f in pilots galley markers tow run tour service mechanics combat helm trade commissions tableaux command mandates stride lifecycle field receipts market94 reenter contacts; do
    sed "s@res://tests/run.gd@$work/run.gd@g" "$project/tests/$f.gd" >"$f.gd"
done
for pack in android.zip ROMA.exe; do
    echo "Testing $pack"
    export XDG_DATA_HOME="$work/data-$pack"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    mkdir -p "$ROMA_TEST_HOME"
    execute check
    execute helm
    execute combat
    execute trade
    execute contacts
    execute market94
    execute receipts
    execute mechanics
    execute stride
    execute commissions
    execute run
    execute run service
    execute service write
    execute service read
    for mode in hist alt; do
        execute run "$mode"
        execute tour "$mode"
        execute reenter "$mode"
        if [[ ${ROMA_AUDIT_OFFICES:-0} == 1 ]]; then
            bash "$project/tests/offices.sh" "$dest" "$ROMA_TEST_HOME" "$pack" "$mode"
        fi
    done
    execute field
    execute tableaux
    execute command
    execute mandates
    execute lifecycle
    execute pilots
    execute galley
    execute tow
    execute markers
done
