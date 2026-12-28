#!/usr/bin/env bash
# More endings of local branches. Seeds are produced in isolation on each run.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/variants.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
if [[ ${2:-windows} == combinations ]]; then
    pack=android.zip
    python3 - "$dest/ROMA.apk" <<'PYTHON'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as apk, zipfile.ZipFile("android.zip","w") as out:
    for name in apk.namelist():
        if name.startswith("assets/") and not name.endswith("/"):
            out.writestr(name[7:], apk.read(name))
PYTHON
    cases=('alt water' 'alt admit' 'alt reserve water' 'alt admit reserve' 'alt admit east' 'alt republic' 'alt republic reserve' 'alt admit republic reserve')
else
    pack=ROMA.exe
    unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
    cases=('hist watch reserve' 'alt admit water' 'alt reserve' 'alt admit reserve water' 'alt east' 'alt admit republic' 'alt pompey' 'alt east relief' 'alt admit republic relief' 'alt pompey relief')
fi
trial() {
    local driver=$1
    shift
    local path="$project/tests/$driver"
    if [[ $driver == reenter ]]; then path="$work/reenter"; fi
    echo "$driver $*"
    local status=0
    timeout 420 godot --headless --audio-driver Dummy --main-pack "$work/$pack" --resolution 1280x720 --fixed-fps 60 --script "$path.gd" -- "$@" >qa.log 2>&1 || status=$?
    cat qa.log
    if grep -Eq '(^| )ERROR:|^FAIL[: ]' qa.log; then return 1; fi
    return "$status"
}
export XDG_DATA_HOME="$work/seed"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
mkdir "$XDG_DATA_HOME"
sed "s@res://tests/run.gd@$project/tests/run.gd@g" "$project/tests/reenter.gd" > "$work/reenter.gd"
if [[ $pack == ROMA.exe ]]; then trial run hist; fi
trial run alt
for choices in "${cases[@]}"; do
    export XDG_DATA_HOME="$work/case-${choices// /-}"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    cp -R "$work/seed" "$XDG_DATA_HOME"
    read -r -a args <<<"$choices"
    trial tour "${args[@]}"
    trial reenter "${args[@]}"
done
