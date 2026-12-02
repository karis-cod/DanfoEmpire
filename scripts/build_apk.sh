#!/usr/bin/env bash
# Builds a debug APK with the "Android" export preset.
# Needs: Android export templates, JDK 17, Android SDK and debug keystore set in
# Godot's Editor Settings (Team Guide section 4).
set -eu
cd "$(dirname "$0")/.."
. scripts/godot_bin.sh

# The open editor holds the godot-mcp port; do not start a second server.
export GODOT_MCP_DISABLE_SERVER=1

GODOT_BIN="$(find_godot)" || { echo "build_apk: Godot not found. Set GODOT." >&2; exit 1; }
mkdir -p build
apk="build/danfo-empire-debug.apk"
# Release template signed with the Android debug key: installs on any phone and
# needs no debug template. Override the GODOT_ANDROID_KEYSTORE_RELEASE_* vars for
# a real release key.
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-$HOME/.android/debug.keystore}"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="${GODOT_ANDROID_KEYSTORE_RELEASE_USER:-androiddebugkey}"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:-android}"
"$GODOT_BIN" --headless --path . --export-release "Android" "$apk"
[ -f "$apk" ] || { echo "build_apk: no APK produced" >&2; exit 1; }
echo "build_apk: $apk ($(du -h "$apk" | cut -f1))"
echo "Copy $apk to the phone (USB file transfer, Drive or WhatsApp) and open it to install."
