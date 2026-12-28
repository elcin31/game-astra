#!/usr/bin/env bash
# Optional independent GLB audit using the local project installation.
set -euo pipefail
cd "$(dirname "$0")/.."
ba() { bash tools/baku.sh "$@"; }
ba session.ping
trap 'ba session.shutdown' EXIT
for key in caesar octavian augustus antony agrippa pompey cleopatra; do
    ba asset.import --path "$PWD/art/regalia/$key.glb"
done
ba script.run --code 'return Array.from(C.scene.objects).filter(o=>o.type==="MESH" && o.name!=="Cube").map(o=>({name:o.name, vertices:o.data.vertices.length, faces:o.data.polygons.length, animated:Boolean(o.animation_data), skinned:o.vertex_groups.length>0, size:Array.from(o.dimensions)}))'
