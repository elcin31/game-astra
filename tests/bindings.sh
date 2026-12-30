#!/usr/bin/env bash
# Inspect instances from both immediately adjacent releases, with identical drivers.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/bindings.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
for file in ROMA.apk ROMA-Windows-x64.zip; do
    echo "$file"
    git -C "$project" show "v0.9.8:dist/$file" >last
    sha256sum last "$dest/$file"
    for src in last "$dest/$file"; do
        if [[ $file == ROMA.apk ]]; then
            pack=mobile.zip
            python3 - "$src" <<'PY'
from zipfile import ZipFile
import sys
with ZipFile(sys.argv[1]) as z, ZipFile("mobile.zip","w") as out:
    for f in z.namelist():
        if f.startswith('assets/') and not f.endswith('/'):
            out.writestr(f[7:],z.read(f))
PY
        else
            pack=ROMA.exe
            unzip -qo "$src" ROMA.exe
        fi
        for driver in bindings sleeves steering; do
            XDG_DATA_HOME="$work/data" timeout 180 godot --headless --audio-driver Dummy --main-pack "$work/$pack" --script "$project/tests/$driver.gd" 2>&1 | tee result.log
            grep -Eq "^${driver^^}( .*)? FAILED 0$" result.log
            if grep -Eq 'ERROR:|^FAIL|leaked at exit' result.log; then exit 1; fi
        done
    done
    unlink "$pack"
done
