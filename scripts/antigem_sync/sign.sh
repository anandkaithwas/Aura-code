#!/usr/bin/env bash
# Checks that a built APK is the Aura-Code version it should be, then signs it with Aura-Code's key.
# Usage: sign.sh <in.apk> <out.apk> <version> <keystore>
set -euo pipefail
TOOLS=$(ls -d "$ANDROID_HOME"/build-tools/*/ | sort -V | tail -1)
INFO=$("$TOOLS/aapt2" dump badging "$1")
for want in "package: name='ai.antidev'" "versionName='$3'" "application-label:'Aura-Code Dev'"; do
    grep -qF "$want" <<< "$INFO" || { echo "::error::The APK is not Aura-Code v$3: no $want"; exit 1; }
done
"$TOOLS/apksigner" sign --ks "$4" --ks-pass pass:android --ks-key-alias androiddebugkey --key-pass pass:android --out "$2" "$1"
"$TOOLS/apksigner" verify --print-certs "$2" | head -3
