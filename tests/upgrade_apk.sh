#!/usr/bin/env bash
# Read bytecode directly from released APKs. No platform installation or Android runtime here.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/apk-upgrade.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
extract_pack(){
    python3 - "$@" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as apk, zipfile.ZipFile(sys.argv[2],"w") as out:
    for name in apk.namelist():
        if name.startswith("assets/") and not name.endswith("/"):
            out.writestr(name[7:], apk.read(name))
    assert "project.binary" in out.namelist()
PY
}
execute(){
    local pack=$1
    local script=$2
    shift 2
    local status=0
    timeout 600 godot --headless --audio-driver Dummy --main-pack "$work/$pack.zip" --resolution 1280x720 --fixed-fps 60 --script "$script" -- "$@" >qa.log 2>&1 || status=$?
    cat qa.log
    if grep -Eq '(^| )ERROR:|^FAIL[: ]' qa.log; then return 1; fi
    return "$status"
}
extract_pack "$dest/ROMA.apk" current.zip
for tag in v0.2.0 v0.9.1 v0.9.2 v0.9.3 v0.9.4 v0.9.5 v0.9.6 v0.9.7; do
    echo "Android resources $tag -> current"
    export XDG_DATA_HOME="$work/data-$tag"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    mkdir -p "$ROMA_TEST_HOME"
    git -C "$project" show "$tag:dist/ROMA.apk" >old.apk
    sha256sum old.apk "$dest/ROMA.apk"
    extract_pack old.apk old.zip
    git -C "$project" show "$tag:tests/service.gd" >service.gd
    execute old "$work/service.gd" write
    if [[ $tag != v0.2.0 ]]; then
        for mode in hist alt; do
            for driver in run tour; do
                git -C "$project" show "$tag:tests/$driver.gd" >"$driver.gd"
                execute old "$work/$driver.gd" "$mode"
            done
        done
    fi
    find "$XDG_DATA_HOME" -type f -name 'roma_*' -exec sha256sum {} + >original.sums
    test -s original.sums
    if [[ $tag == v0.2.0 ]]; then
        execute current "$project/tests/service.gd" read
    else
        schema=4
        if [[ $tag == v0.9.2 ]]; then schema=5; fi
        if [[ $tag == v0.9.3 || $tag == v0.9.4 || $tag == v0.9.5 || $tag == v0.9.6 || $tag == v0.9.7 ]]; then schema=6; fi
        execute current "$project/tests/migrate.gd" "$schema"
    fi
    sha256sum -c original.sums
done
