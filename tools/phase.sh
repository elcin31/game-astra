#!/bin/bash
# Export an immutable phase from Git while development continues in main.
set -euo pipefail
cd "$(dirname "$0")/.."
commit=$(git rev-parse --verify "${1:-HEAD}^{commit}")
out="$PWD/build/phase-${commit:0:8}"
mkdir -p "$out/build"
git archive "$commit" project.godot art game characters ui world tools/build.sh export_presets.cfg build/.gdignore | tar -xf - -C "$out"
cd "$out"
bash tools/build.sh
cd build
sha256sum -c SHA256SUMS
unzip -tq ROMA-Windows-x64.zip
if [[ -n "${BUILD_TOOLS:-}" ]]; then
    "$BUILD_TOOLS/apksigner" verify --print-certs ROMA.apk |head -2
    "$BUILD_TOOLS/zipalign" -c -P 16 4 ROMA.apk
    "$BUILD_TOOLS/aapt2" dump badging ROMA.apk > manifest.txt
    head -1 manifest.txt
fi
echo "Exported $commit to $out/build"
