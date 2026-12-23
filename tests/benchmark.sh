#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/bench
for test in forum battle forest night sailing travel; do
    log=build/bench/$test
    godot --audio-driver Dummy --resolution 640x360 "tests/$test.tscn" -- "${1:-60}" >"$log.log" 2>&1 &
    pid=$!
    : > "$log.ps"
    while kill -0 "$pid" 2>/dev/null; do
        ps -p "$pid" -o etimes=,rss=,%cpu= >> "$log.ps" || true
        sleep 1
    done
    wait "$pid"
    if grep 'ERROR' "$log.log"; then exit 1; fi
    grep '^{' "$log.log" |tail -1
done
