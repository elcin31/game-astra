#!/usr/bin/env bash
# No platform installation. Run unmodified game logic from each release in a
# separate Linux Godot process. No test assets or save data in the game packs.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/sounding.XXXXXX")
trap 'rm -rf "$work"' EXIT
sed "s@res://tests/run.gd@$project/tests/run.gd@g" tests/migrate98.gd >"$work/driver.gd"
if [[ ${2:-} == menu ]]; then
    sed "s@res://tests/run.gd@$project/tests/run.gd@g" tests/civic_input.gd >"$work/civic.gd"
    sed "s@res://tests/civic_input.gd@$work/civic.gd@g" tests/harbour_menu.gd >"$work/menu.gd"
fi
cd "$work"
for file in ROMA.apk ROMA-Windows-x64.zip; do
    echo "$file"
    git -C "$project" show "v0.9.7:dist/$file" >last
    sha256sum last "$dest/$file"
    python3 - "$dest/$file" <<'PY'
from zipfile import ZipFile
import sys
for src,name in [('last','v097'), (sys.argv[1],'v098')]:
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
    phases=(seed accept resume)
    if [[ ${2:-} == menu ]]; then phases=(seed take serve check); fi
    for phase in "${phases[@]}"; do
        driver=driver.gd
        match=SOUNDING
        if [[ ${2:-} == menu && $phase != seed ]]; then
            driver=menu.gd
            match=HARBOUR_MENU
        fi
        pack="v098.$ext"
        if [[ $phase == seed ]]; then pack="v097.$ext"; fi
        timeout 300 godot --headless --audio-driver Dummy --fixed-fps 60 --main-pack "$work/$pack" --script "$work/$driver" -- "$phase" >qa.log 2>&1 || { cat qa.log; exit 1; }
        cat qa.log
        grep -Eq "^$match [0-9]+ FAILED 0$" qa.log
        if grep -Eq 'ERROR:|^FAIL|leaked at exit' qa.log; then exit 1; fi
        if [[ $phase == seed ]]; then
            find "$XDG_DATA_HOME" -name 'roma_*_3' -exec sha256sum {} + >original.sha256
            test "$(wc -l <original.sha256)" = 2
        else
            sha256sum -c original.sha256
        fi
    done
done
