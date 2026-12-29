#!/usr/bin/env bash
# 3D approach and user input. The driver receives only exported resources.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
work=$(mktemp -d "${TMPDIR:-$project/build}/record.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
export XDG_DATA_HOME="$work/data"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
export ROMA_FRAMES="${ROMA_FRAMES:-$project/build/stills96}"
mkdir -p "$XDG_DATA_HOME" "$ROMA_FRAMES"
sed "s@res://tests/run.gd@$project/tests/run.gd@g" "$project/tests/registry.gd" >driver.gd
godot --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 15 \
    --write-movie "$work/take.avi" --main-pack "$work/ROMA.exe" --script "$work/driver.gd" -- film
ffmpeg -y -loglevel error -i take.avi -c:v libx264 -threads 2 -preset medium -crf 17 -c:a aac \
    -b:a 160k -pix_fmt yuv420p -movflags +faststart "$project/build/ROMA-0.9.6.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,nb_frames,duration -of default=nw=1 "$project/build/ROMA-0.9.6.mp4"
godot --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 15 --audio-driver Dummy --main-pack "$work/ROMA.exe" --script "$work/driver.gd" -- courier
