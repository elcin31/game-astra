#!/usr/bin/env bash
# Read the 0.9.8 saves using the current game. Never use a player's profile.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "${TMPDIR:-$project/build}/career.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
for file in run civic_input harbour_menu career; do
    sed "s@res://tests/@$work/@g" "$project/tests/$file.gd" >"$file.gd"
done
for file in ROMA.apk ROMA-Windows-x64.zip; do
    git -C "$project" show v0.9.8:dist/"$file" >last
    sha256sum last "$dest/$file"
    python3 - "$file" "$dest/$file" <<'PY'
from zipfile import ZipFile
import sys
for source,target in (("last","old"),(sys.argv[2],"new")):
    with ZipFile(source) as bundle:
        if sys.argv[1]=="ROMA.apk":
            with ZipFile(target+".zip","w") as out:
                for f in bundle.namelist():
                    if f.startswith('assets/') and not f.endswith('/'):
                        out.writestr(f[7:],bundle.read(f))
        else:
            with open(target+".exe","wb") as out:
                out.write(bundle.read("ROMA.exe"))
PY
    ext=exe
    if [[ $file == ROMA.apk ]];then ext=zip;fi
    export XDG_DATA_HOME="$work/data-$ext"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    mkdir "$XDG_DATA_HOME"
    for phase in seed visit resume;do
        build=new
        if [[ $phase == seed ]];then build=old;fi
        launch=(--main-pack "$work/$build.$ext")
        if [[ ${2:-} == source && $phase != seed ]]; then launch=(--path "$project");fi
        timeout 240 godot --headless --audio-driver Dummy --fixed-fps 60 "${launch[@]}" --script "$work/career.gd" -- "$phase" >qa.log 2>&1 || { tail -28 qa.log;exit 1; }
        cat qa.log
        grep -Eq "^CAREER $phase [0-9]+ FAILED 0$" qa.log
        if grep -Eq 'ERROR:|^FAIL|leaked at exit' qa.log;then exit 1;fi
        if [[ $phase == seed ]];then
            find "$XDG_DATA_HOME" -type f -name 'roma_*_[123]' -exec sha256sum {} + >original.sha256
            test "$(wc -l < original.sha256)" = 6
        else
            sha256sum -c original.sha256
        fi
    done
    unlink old.$ext
    unlink new.$ext
    if [[ ${2:-} == source ]];then break;fi
done
