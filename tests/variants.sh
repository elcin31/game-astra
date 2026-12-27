#!/usr/bin/env bash
# More endings of local branches. Seeds are produced in isolation on each run.
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
dest=$(realpath "${1:-dist}")
work=$(mktemp -d "$project/build/variants.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
unzip -qo "$dest/ROMA-Windows-x64.zip" ROMA.exe
trial() {
    local driver=$1
    shift
    echo "$driver $*"
    local status=0
    timeout 240 godot --headless --audio-driver Dummy --main-pack "$work/ROMA.exe" --resolution 1280x720 --fixed-fps 60 --script "$project/tests/$driver.gd" -- "$@" >qa.log 2>&1 || status=$?
    cat qa.log
    if grep -Eq '(^| )ERROR:|^FAIL[: ]' qa.log; then return 1; fi
    return "$status"
}
export XDG_DATA_HOME="$work/seed"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
mkdir "$XDG_DATA_HOME"
trial run hist
trial run alt
for choices in 'hist watch reserve' 'alt admit water' 'alt reserve' 'alt admit reserve water' 'alt east' 'alt admit republic'; do
    export XDG_DATA_HOME="$work/case-${choices// /-}"
    export ROMA_TEST_HOME="$XDG_DATA_HOME"
    cp -R "$work/seed" "$XDG_DATA_HOME"
    read -r -a args <<<"$choices"
    trial tour "${args[@]}"
done
