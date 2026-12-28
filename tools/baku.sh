#!/usr/bin/env bash
# Linux x64. Keep the optional authoring tool out of the game, profile and system PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
base="$PWD/build/baku"
export BAKU_PREFIX="$base/prefix" BAKU_INSTALL="$base/bin" HOME="$base/home" BAKU_RUNTIME_DIR="$base/runtime"
mkdir -p "$HOME" "$BAKU_RUNTIME_DIR"
if [[ ${1:-} == install ]]; then
    curl -fsSL https://anoma.ly/release/baku/cli/stable/install -o "$base/install"
    echo "691945d7525d26a2932b183ef86966e66c9d79ba5f013ed2c7df9e3ea6570665  $base/install" | sha256sum --check
    # The upstream installer verifies the release signature and platform tarball.
    BAKU_CHANNEL=stable sh "$base/install"
    exit
fi
ba() { "$BAKU_INSTALL/ba" --session roma94 "$@"; }
if [[ ${1:-} == check ]]; then
    ba session.ping
    ba asset.import --path "$PWD/art/${2:-caesar}_bust.glb"
    ba script.run --code 'return Array.from(C.scene.objects).filter(o=>o.type==="MESH").map(o=>({name:o.name, vertices:o.data.vertices.length, faces:o.data.polygons.length, animated:Boolean(o.animation_data), skinned:o.vertex_groups.length>0}))'
else
    ba "$@"
fi
