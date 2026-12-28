#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=$(realpath "${1:-build}")
work=$(mktemp -d "${TMPDIR:-$PWD/build}/graph.XXXXXX")
trap 'rm -rf "$work"' EXIT
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe -d "$work"
python3 - "$dest/ROMA.apk" "$work/android.zip" <<'PY'
import sys,zipfile
with zipfile.ZipFile(sys.argv[1]) as apk,zipfile.ZipFile(sys.argv[2],"w") as out:
    for name in apk.namelist():
        if name.startswith("assets/") and not name.endswith("/"):
            out.writestr(name[7:],apk.read(name))
PY
export XDG_DATA_HOME="$work/data"
mkdir -p "$XDG_DATA_HOME"
args=(--script "$PWD/tests/graph94.gd")
if [[ ${2:-graph} == wine ]]; then
    (cd docs/results094/wine && sha256sum -c ../wine.sha256)
    args=(--script "$PWD/tests/wine_slots.gd" -- "$PWD/docs/results094/wine")
fi
for pack in ROMA.exe android.zip; do
    echo "$pack"
    godot --headless --audio-driver Dummy --main-pack "$work/$pack" "${args[@]}"
done
