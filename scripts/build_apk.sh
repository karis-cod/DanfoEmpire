#!/usr/bin/env bash
# Builds a debug APK with the "Android" export preset.
# Needs: Android export templates, JDK 17, Android SDK and debug keystore set in
# Godot's Editor Settings (Team Guide section 4).
set -eu
cd "$(dirname "$0")/.."
. scripts/godot_bin.sh

GODOT_BIN="$(find_godot)" || { echo "build_apk: Godot not found. Set GODOT." >&2; exit 1; }
mkdir -p build
apk="build/danfo-empire-debug.apk"
"$GODOT_BIN" --headless --path . --export-debug "Android" "$apk"
[ -f "$apk" ] || { echo "build_apk: no APK produced" >&2; exit 1; }
echo "build_apk: $apk ($(du -h "$apk" | cut -f1))"
echo "Copy $apk to the phone (USB file transfer, Drive or WhatsApp) and open it to install."
