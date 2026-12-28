#!/usr/bin/env bash
# Real-time rendering of the Windows archive. Run on a test Wine prefix.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-build}")
work=$(mktemp -d "${TMPDIR:-$project/build}/stress.XXXXXX")
echo "Reports in $work"
cd "$work"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
export LP_NUM_THREADS=${LP_NUM_THREADS:-2}
"${WINELOADER:-wine}" ROMA.exe --rendering-method gl_compatibility --rendering-driver opengl3 \
    --resolution 640x360 --audio-driver Dummy --log-file "Z:${work//\//\\}\\soak.log" -- --roma-soak 1800 >runner.log 2>&1 &
soakpid=$!
echo 'elapsed_s,rss_KiB,cpu_percent' >process.csv
while kill -0 "$soakpid" 2>/dev/null; do
    ps -p "$soakpid" -o etimes=,rss=,%cpu= | awk 'NF==3 { print $1","$2","$3 }' >>process.csv || true
    sleep 4
done
wait "$soakpid"
python3 "$project/tools/check_soak.py" soak.log --process process.csv --output soak.json
