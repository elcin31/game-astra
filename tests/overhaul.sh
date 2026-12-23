#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
output=build/ab
renderer=()
if [[ "${RENDERER:-}" == "mobile" ]]; then
 output=build/ab_mobile
 renderer=(--rendering-method mobile --rendering-driver vulkan)
fi
mkdir -p "$output"
export LP_NUM_THREADS=2
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/checks.XXXXXX")"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
trap 'rm -rf "$ROMA_TEST_HOME"' EXIT
for item in "$@"; do
 case "$item" in
  forum|battle|camp|editor|battle40) test=tests/$item.tscn;;
  *) test=tests/fire.tscn;;
 esac
 : > "$output/$item.ps"
 ( godot "${renderer[@]}" --audio-driver Dummy --resolution 640x360 "$test" -- "${SEC:-12}" "$item" > "$output/$item.log" 2>&1 & p=$!
 while kill -0 $p 2>/dev/null; do ps -p $p -o etimes=,rss=,%cpu= >>"$output/$item.ps" || true; sleep 1; done; wait $p )
 if grep ERROR "$output/$item.log"; then exit 1; fi
 echo "$item"; tail -1 "$output/$item.log"
done
