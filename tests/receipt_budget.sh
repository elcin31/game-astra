#!/usr/bin/env bash
# A/B camera loop using real packs and the same character position and save.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/desk.XXXXXX")
trap 'rm -rf "$work"' EXIT
(cd docs/results096/wine; sha256sum -c ../wine.sha256)
git show v0.9.7:dist/ROMA.apk > "$work/previous.apk"
cd "$work"
python3 - "$dest/ROMA.apk" <<'PY'
import sys,zipfile
for source,target in (("previous.apk","old.zip"),(sys.argv[1],"new.zip")):
    with zipfile.ZipFile(source) as apk, zipfile.ZipFile(target,'w') as bundle:
        for name in apk.namelist():
            if name.startswith('assets/') and not name.endswith('/'):
                bundle.writestr(name[7:],apk.read(name))
PY
sha256sum previous.apk "$dest/ROMA.apk"
packs=(old new new old)
label=DESK
size=640x360
if [[ ${2:-timing} == views ]]; then
    test -d "${ROMA_DESK:?Set ROMA_DESK to an absolute output directory}"
    packs=(old new)
    label=VIEW
    size=960x540
elif [[ ${2:-timing} == port ]]; then
    label=PORT
fi
for pack in "${packs[@]}"; do
    export XDG_DATA_HOME="$work/data-$pack"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    save="$XDG_DATA_HOME/godot/app_userdata/ROMA - Fall of the Republic"
    mkdir -p "$save"
    cp "$project/docs/results096/wine/roma_history_3" "$save/"
    timeout 900 godot --rendering-method mobile --rendering-driver vulkan --resolution "$size" --fixed-fps 30 --audio-driver Dummy --main-pack "$work/$pack.zip" --script "$project/tests/receipt_budget.gd" -- "$label" >desk.log 2>&1 || { cat desk.log; exit 1; }
    cat desk.log
    grep -q "^$label {" desk.log
    if grep -Eq 'ERROR:|^FAIL|leaked at exit' desk.log; then exit 1; fi
done
