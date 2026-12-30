#!/usr/bin/env bash
# Verify packaged files and their identity. Use the same Android SDK as the export.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:-build}
bt=${BUILD_TOOLS:-"${ANDROID_HOME:?Set BUILD_TOOLS or ANDROID_HOME}/build-tools/36.0.0"}
apk="$dest/ROMA.apk"
exe="$dest/ROMA-Windows-x64.zip"
(cd "$dest" && sha256sum -c SHA256SUMS)
unzip -tq "$apk"
unzip -tq "$exe"
unzip -Z1 "$exe" | grep -Fx ROMA.exe
manifest=$("$bt/aapt2" dump badging "$apk")
ver=$(sed -n 's/^config\/version="\([^"]*\)"/\1/p' project.godot)
code=$(sed -n 's/^version\/code=//p' export_presets.cfg)
grep -F "package: name='org.gameastra.roma' versionCode='$code' versionName='$ver'" <<<"$manifest"
grep -Fx "native-code: 'arm64-v8a'" <<<"$manifest"
if grep -F 'android.permission.INTERNET' <<<"$manifest"; then exit 1; fi
"$bt/zipalign" -c -P 16 4 "$apk"
signature=$("$bt/apksigner" verify --verbose --print-certs "$apk")
grep -E 'Verified using v[23] scheme|certificate SHA-256 digest' <<<"$signature"
if [[ -n "${PREVIOUS_APK:-}" ]]; then
    old=$("$bt/apksigner" verify --print-certs "$PREVIOUS_APK" |grep 'certificate SHA-256 digest')
    grep -Fx "$old" <<<"$signature" >/dev/null
    oldmanifest=$("$bt/aapt2" dump badging "$PREVIOUS_APK")
    grep -F "package: name='org.gameastra.roma'" <<<"$oldmanifest"
    oldcode=$(sed -n "s/^package: .*versionCode='\([0-9]*\)'.*/\1/p" <<<"$oldmanifest")
    test "$code" -gt "$oldcode"
fi
files=$(unzip -Z1 "$apk")
for book in caesar heirs principate alternative crossing catalog operations hearings mandates commanders; do
    grep -Fx "assets/game/books/$book.gdc" <<<"$files" > /dev/null
done
for area in barge libra portus harpax sounding coffer registry rations valley forum rome pharsalus alexandria curia thapsus munda boarding perusia philippi straits augusta nola germania sabina cydnus rostra brundisium implements caesar_bust octavian_bust augustus_bust antony_bust agrippa_bust pompey_bust cleopatra_bust; do
    grep -Fx "assets/art/$area.glb.import" <<<"$files" > /dev/null
done
for key in caesar octavian augustus antony agrippa pompey cleopatra; do grep -Fx "assets/art/regalia/$key.glb.import" <<<"$files" > /dev/null; done
for icon in art/wares/*.svg; do grep -Fx "assets/$icon.import" <<<"$files" > /dev/null; done
echo "ROMA $ver verified"
