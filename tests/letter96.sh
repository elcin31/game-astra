#!/usr/bin/env bash
# Resumption in the middle of IV, including a different decision in each chronicle.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/letters.XXXXXX")
trap 'rm -rf "$work"' EXIT
sed "s@res://tests/run.gd@$project/tests/run.gd@g" tests/letter96.gd >"$work/driver.gd"
git show v0.9.5:dist/ROMA-Windows-x64.zip |python3 -c 'from zipfile import ZipFile; import io,sys; open(sys.argv[1],"wb").write(ZipFile(io.BytesIO(sys.stdin.buffer.read())).read("ROMA.exe"))' "$work/previous.exe"
cd "$work"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
export ROMA_TEST_HOME="$work/data"
export XDG_DATA_HOME=$ROMA_TEST_HOME
mkdir "$XDG_DATA_HOME"
sha256sum previous.exe ROMA.exe
for phase in seed accept resume; do
    pack=ROMA.exe
    if [[ $phase == seed ]]; then pack=previous.exe; fi
    timeout 240 godot --headless --audio-driver Dummy --fixed-fps 60 --main-pack "$work/$pack" --script "$work/driver.gd" -- "$phase" >qa.log 2>&1 || { cat qa.log; exit 1; }
    cat qa.log
    grep -Eq '^LETTER [0-9]+ FAILED 0$' qa.log
    if grep -Eq 'ERROR:|^FAIL|leaked at exit' qa.log; then exit 1; fi
    if [[ $phase == seed ]]; then
        find data -name 'roma_*_3' -exec sha256sum {} + >original.sha256
        test "$(wc -l <original.sha256)" = 2
    else
        sha256sum -c original.sha256
    fi
done
