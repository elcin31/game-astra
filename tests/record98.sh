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
export ROMA_FRAMES="${ROMA_FRAMES:-$project/build/stills98}"
mkdir -p "$XDG_DATA_HOME" "$ROMA_FRAMES"
for track in pilots tow; do
sed "s@res://tests/run.gd@$project/tests/run.gd@g" "$project/tests/$track.gd" >driver.gd
godot --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 15 \
    --write-movie "$work/${track}.avi" --main-pack "$work/ROMA.exe" --script "$work/driver.gd" -- film 2>&1 | tee film.log
grep -Eq '^(PILOTS|TOW) [0-9]+ FAILED 0$' film.log
if grep -Eq 'ERROR:|^FAIL|leaked at exit' film.log; then exit 1; fi
done
printf 'file pilots.avi\nfile tow.avi\n' > clips
ffmpeg -y -loglevel error -f concat -i clips -c:v libx264 -threads 2 -preset medium -crf 17 -c:a aac \
    -b:a 160k -pix_fmt yuv420p -movflags +faststart "$project/build/ROMA-0.9.8.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,nb_frames,duration -of default=nw=1 "$project/build/ROMA-0.9.8.mp4"
