#!/usr/bin/env bash
# Verify a published revision against this checkout and the preceding APK.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=$(mktemp -d "${TMPDIR:-$PWD/build}/downloads.XXXXXX")
trap 'rm -rf "$dest"' EXIT
ref=${1:-$(git rev-parse HEAD)}
commit=$(git rev-parse --verify "$ref^{commit}")
echo "Verifying elcin31/game-astra $commit"
base="https://raw.githubusercontent.com/elcin31/game-astra/$commit/dist"
fetch() {
    curl -fsSL --retry 3 --max-time 180 "$base/$1" -o "$dest/$1"
    cmp "$dest/$1" "dist/$1"
    echo "Identical $1"
}
fetch SHA256SUMS
while read -r hash file; do
    [[ "$hash" =~ ^[0-9a-f]{64}$ && "$file" =~ ^ROMA[-0-9.a-zA-Z]+$ ]]
    fetch "$file"
done <dist/SHA256SUMS
git show v0.9.8:dist/ROMA.apk > "$dest/previous.apk"
PREVIOUS_APK="$dest/previous.apk" bash tools/verify.sh "$dest"
