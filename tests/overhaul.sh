#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/ab
export LP_NUM_THREADS=2
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/checks.XXXXXX")"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
trap 'rm -rf "$ROMA_TEST_HOME"' EXIT
for item in "$@"; do
 case "$item" in
  forum|battle|camp|editor|battle40) test=tests/$item.tscn;;
  *) test=tests/fire.tscn;;
 esac
 : > build/ab/$item.ps
 ( godot --audio-driver Dummy --resolution 640x360 "$test" -- "${SEC:-12}" "$item" > build/ab/$item.log 2>&1 & p=$!
 while kill -0 $p 2>/dev/null; do ps -p $p -o etimes=,rss=,%cpu= >>build/ab/$item.ps || true; sleep 1; done; wait $p )
 if grep ERROR "build/ab/$item.log"; then exit 1; fi
 echo "$item"; tail -1 build/ab/$item.log
done
