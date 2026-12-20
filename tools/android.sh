#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
: "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:?Set signing key path externally}"
: "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:?Set alias externally}"
: "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:?Set password externally}"
mkdir -p build
apk=build/CASE_ZERO_1.0_ANDROID.apk
godot --headless --import
godot --headless --export-release Android "$apk"
apksigner verify --verbose "$apk"
unzip -tq "$apk"
aapt dump badging "$apk" | grep -E "package:|native-code|sdkVersion|targetSdkVersion|uses-permission|screen.landscape"
sha256sum "$apk"
