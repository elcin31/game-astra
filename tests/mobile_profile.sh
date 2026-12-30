#!/usr/bin/env bash
# Linux lab only. This exercises the Mobile render path on the available Vulkan driver.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=$(mktemp -d "$PWD/build/mobile.XXXXXX")
echo "Reports: $dest"
export XDG_DATA_HOME="$dest/data" ROMA_TEST_HOME="$dest/data"
mkdir -p "$XDG_DATA_HOME"
# Keep a hung driver exit distinct from a successful performance sample.
duration=${1:-30}
[[ $duration =~ ^[1-9][0-9]*$ ]] || { echo 'Duration must be a positive number of seconds' >&2; exit 2; }
measure() {
    local name=$1
    shift
    godot --rendering-method mobile --rendering-driver vulkan --audio-driver Dummy --resolution 640x360 "$@" >"$dest/$name.log" 2>&1 &
    local pid=$!
    local deadline=$((SECONDS + duration + 180))
    while kill -0 "$pid" 2>/dev/null; do
        ps -p "$pid" -o etimes=,rss=,%cpu= >>"$dest/$name.ps" || true
        if (( SECONDS > deadline )); then
            echo "Timeout while running $name, pid=$pid" >&2
            ps -L -p "$pid" -o pid,tid,etimes,time,pcpu,state,wchan:22,comm >"$dest/$name.hang" || true
            kill -TERM "$pid" 2>/dev/null || true
            sleep 3
            kill -KILL "$pid" 2>/dev/null || true
            wait "$pid" || true
            exit 124
        fi
        sleep 1
    done
    wait "$pid"
    if grep 'ERROR' "$dest/$name.log"; then exit 1; fi
    grep -E '^\{|^FIRE_PATH ' "$dest/$name.log"
}
for test in forum battle forest night sailing travel; do
    measure "$test" "tests/$test.tscn" -- "$duration"
done
if [[ ${2:-full} == scenes ]]; then exit 0; fi
for tier in low auto; do
    for fires in on off; do
        measure "$tier-$fires" --fixed-fps 30 -s tests/approach.gd -- "$tier" "$fires"
    done
done
