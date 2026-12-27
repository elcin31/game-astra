#!/usr/bin/env bash
# An external Godot driver against a packed game. Does not read the user's save folder.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
work=$(mktemp -d "$project/build/record.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
export XDG_DATA_HOME="$work/data"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
mkdir "$XDG_DATA_HOME"
godot --rendering-method gl_compatibility --resolution 960x540 --fixed-fps 15 \
    --write-movie "$work/take.avi" --main-pack "$work/ROMA.exe" --script "$project/tests/film93.gd"
ffmpeg -y -loglevel error -i take.avi -c:v libx264 -threads 2 -preset medium -crf 18 -c:a aac \
    -b:a 160k -pix_fmt yuv420p -movflags +faststart "$project/build/ROMA-0.9.3.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,nb_frames,duration -of default=nw=1 "$project/build/ROMA-0.9.3.mp4"
