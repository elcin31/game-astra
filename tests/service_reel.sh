#!/usr/bin/env bash
# Independent campaign and recorded proof of the existing combat, store and helm.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
work=$(mktemp -d "$project/build/reel.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
export XDG_DATA_HOME="$work/data"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
mkdir "$XDG_DATA_HOME"
for stage in run tour; do
    godot --headless --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 \
        --main-pack "$work/ROMA.exe" --script "$project/tests/$stage.gd" -- hist
done
godot --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 15 \
    --write-movie "$work/take.avi" --main-pack "$work/ROMA.exe" --script "$project/tests/film.gd"
ffmpeg -y -loglevel error -i take.avi -c:v libx264 -threads 2 -preset medium -crf 18 -c:a aac \
    -b:a 160k -pix_fmt yuv420p -movflags +faststart "$project/build/ROMA-0.9.3-combat.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,nb_frames,duration -of default=nw=1 "$project/build/ROMA-0.9.3-combat.mp4"
