#!/usr/bin/env bash
# No platform installation. Run unmodified game logic from each release in a
# separate Linux Godot process. No test assets or save data in the game packs.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/perusia.XXXXXX")
trap 'rm -rf "$work"' EXIT
sed "s@res://tests/run.gd@$project/tests/run.gd@g" tests/migrate97.gd >"$work/driver.gd"
cd "$work"
for file in ROMA.apk ROMA-Windows-x64.zip; do
    echo "$file"
    git -C "$project" show "v0.9.6:dist/$file" >last
    sha256sum last "$dest/$file"
    python3 - "$dest/$file" <<'PY'
from zipfile import ZipFile
import sys
for src,name in [('last','v096'), (sys.argv[1],'v097')]:
    with ZipFile(src) as z:
        if 'ROMA.exe' in z.namelist():
            with open(name+'.exe','wb') as out:
                out.write(z.read('ROMA.exe'))
        else:
            with ZipFile(name+'.zip','w') as out:
                for path in z.namelist():
                    if path.startswith('assets/') and not path.endswith('/'):
                        out.writestr(path[7:],z.read(path))
PY
    export XDG_DATA_HOME="$work/data-$file"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    mkdir "$XDG_DATA_HOME"
    ext=exe
    if [[ $file == ROMA.apk ]]; then ext=zip; fi
    for phase in seed accept resume; do
        pack="v097.$ext"
        if [[ $phase == seed ]]; then pack="v096.$ext"; fi
        timeout 300 godot --headless --audio-driver Dummy --fixed-fps 60 --main-pack "$work/$pack" --script "$work/driver.gd" -- "$phase" >qa.log 2>&1 || { cat qa.log; exit 1; }
        cat qa.log
        grep -Eq '^BASKET [0-9]+ FAILED 0$' qa.log
        if grep -Eq 'ERROR:|^FAIL|leaked at exit' qa.log; then exit 1; fi
        if [[ $phase == seed ]]; then
            find "$XDG_DATA_HOME" -name 'roma_*_3' -exec sha256sum {} + >original.sha256
            test "$(wc -l <original.sha256)" = 2
        else
            sha256sum -c original.sha256
        fi
    done
done
