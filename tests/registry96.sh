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
args=()
fps=60
match=REGISTRY
case ${2:-stations} in
    stations) driver=registry;;
    rations) driver=rations; match=PANIS;;
    touch|bread|sound)
        fps=30
        match=DELIVERY_TOUCH
        driver=dispatch_input96
        if [[ $2 == bread ]]; then driver=bread_input97; match=RATIONS_TOUCH; fi
        if [[ $2 == sound ]]; then driver=pilot_input; match=LEAD_TOUCH; fi
        sed "s@res://tests/run.gd@$project/tests/run.gd@g" "$project/tests/civic_input.gd" >civic.gd;;
    wine)
        match=LETTER
        driver=letter96
        args=(-- wine)
        samples="$project/docs/results096"
        (cd "$samples/wine" && sha256sum -c ../wine.sha256);;
    *) exit 2;;
esac
sed -e "s@res://tests/run.gd@$project/tests/run.gd@g" -e "s@res://tests/civic_input.gd@$work/civic.gd@g" "$project/tests/$driver.gd" >driver.gd
for pack in android.zip ROMA.exe; do
    echo "$pack"
    export XDG_DATA_HOME="$work/data-$pack"
    mkdir -p "$XDG_DATA_HOME"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    if [[ $driver == letter96 ]]; then
        save="$XDG_DATA_HOME/godot/app_userdata/ROMA - Fall of the Republic"
        mkdir -p "$save"
        cp "$samples/wine"/roma_* "$save/"
    fi
    timeout 540 godot --headless --audio-driver Dummy --fixed-fps "$fps" --main-pack "$work/$pack" --script "$work/driver.gd" "${args[@]}" 2>&1 | tee results.log
    grep -Eq "^$match [0-9]+ FAILED 0$" results.log
    if grep -Eq 'ERROR:|^FAIL|leaked at exit' results.log; then exit 1; fi
    if [[ $driver == letter96 ]]; then (cd "$save" && sha256sum -c "$samples/wine.sha256"); fi
done
