#!/usr/bin/env bash
# No Android device required. Check identity against all published Android baselines.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:-build}
bt=${BUILD_TOOLS:-"${ANDROID_HOME:?Supply ANDROID_HOME or BUILD_TOOLS}/build-tools/36.0.0"}
tmp=$(mktemp -d "${TMPDIR:-$PWD/build}/identity.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
last=0
signer=
for tag in v0.2.0 v0.9.1 v0.9.2 v0.9.3 v0.9.4 v0.9.5 v0.9.6 v0.9.7 v0.9.8 current; do
    if [[ $tag == current ]]; then
        apk="$dest/ROMA.apk"
    else
        apk="$tmp/old.apk"
        git show "$tag:dist/ROMA.apk" >"$apk"
    fi
    echo "$tag"
    sha256sum "$apk" | cut -d' ' -f1
    manifest=$("$bt/aapt2" dump badging "$apk")
    grep -F "package: name='org.gameastra.roma' " <<<"$manifest"
    grep -Fx "native-code: 'arm64-v8a'" <<<"$manifest"
    code=$(sed -n "s/^package: .*versionCode='\([0-9]*\)'.*/\1/p" <<<"$manifest")
    digest=$("$bt/apksigner" verify --print-certs "$apk" | grep 'certificate SHA-256 digest')
    echo "$digest"
    if [[ -z "$signer" ]]; then signer=$digest; fi
    [[ "$signer" == "$digest" && "$code" -gt "$last" ]]
    last=$code
done
echo "APK identity and ascending version codes OK"
