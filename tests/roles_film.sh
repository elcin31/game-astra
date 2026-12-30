#!/usr/bin/env bash
# Capture a single continuous shot at fixed simulation time. Never reuse live saves.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
work=$(mktemp -d "${TMPDIR:-$project/build}/roles.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
for f in run civic_input harbour_menu roles_film;do
    sed "s@res://tests/@$work/@g" "$project/tests/$f.gd" >"$f.gd"
done
export XDG_DATA_HOME="$work/data"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
export ROMA_FRAMES="${ROMA_FRAMES:-$project/build/roles}"
mkdir -p "$XDG_DATA_HOME" "$ROMA_FRAMES"
for phase in seed film; do
    args=(--headless --audio-driver Dummy)
    if [[ $phase == film && ${2:-} != fast ]];then
        args=(--rendering-method gl_compatibility --write-movie "$work/roles.avi")
    fi
    godot "${args[@]}" --resolution 1280x720 --fixed-fps 15 --main-pack "$work/ROMA.exe" --script "$work/roles_film.gd" -- "$phase" 2>&1 |tee "$phase.log"
    grep -Eq '^ROLES_FILM [0-9]+ FAILED 0$' "$phase.log"
    if grep -Eq 'ERROR:|^FAIL|leaked at exit' "$phase.log";then exit 1;fi
done
if [[ ${2:-} == fast ]];then exit;fi
mp4="$ROMA_FRAMES/roles.mp4"
ffmpeg -y -loglevel error -i roles.avi -c:v libx264 -threads 2 -preset fast -crf 18 -c:a aac -b:a 160k -pix_fmt yuv420p -movflags +faststart "$mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,nb_frames,duration -of default=nw=1 "$mp4"
ffmpeg -v error -xerror -i "$mp4" -f null -
