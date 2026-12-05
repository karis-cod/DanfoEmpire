#!/usr/bin/env bash
# Builds three APKs with the "Android" export preset. The engine is ~25 MB per CPU type,
# so a one-CPU APK is half the size:
#   build/danfo-empire-32bit.apk     older and Android Go phones (armeabi-v7a)
#   build/danfo-empire-64bit.apk     most phones from 2019 on (arm64-v8a)
#   build/danfo-empire-universal.apk both: installs anywhere, twice the size
# Needs: Android export templates, JDK 17, Android SDK and debug keystore set in
# Godot's Editor Settings.
set -eu
cd "$(dirname "$0")/.."
. scripts/godot_bin.sh

GODOT_BIN="$(find_godot)" || { echo "build_apk: Godot not found. Set GODOT." >&2; exit 1; }
mkdir -p build && touch build/.gdignore  # screenshots in build/ must never be imported or exported
# Release template signed with the Android debug key: installs on any phone and
# needs no debug template. Override the GODOT_ANDROID_KEYSTORE_RELEASE_* vars for
# a real release key.
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-$HOME/.android/debug.keystore}"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="${GODOT_ANDROID_KEYSTORE_RELEASE_USER:-androiddebugkey}"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:-android}"

# The CPU types live in export_presets.cfg: switch them per build, then put the file back.
cp export_presets.cfg build/export_presets.cfg.bak
trap 'cp build/export_presets.cfg.bak export_presets.cfg' EXIT

export_one() {  # name v7a arm64
  local apk="build/danfo-empire-$1.apk"
  sed -i -e "s|^architectures/armeabi-v7a=.*|architectures/armeabi-v7a=$2|" \
         -e "s|^architectures/arm64-v8a=.*|architectures/arm64-v8a=$3|" export_presets.cfg
  rm -f "$apk"
  "$GODOT_BIN" --headless --path . --export-release "Android" "$apk" >/dev/null 2>&1 || true
  [ -f "$apk" ] || { echo "build_apk: no $apk produced (run the export in the editor to see why)" >&2; exit 1; }
  echo "build_apk: $apk ($(du -h "$apk" | cut -f1))"
}

# Demo APK for recording the demo video (bash scripts/build_apk.sh demo): plays the run in
# docs/DEMO_SCRIPT.md by itself (src/autoload/demo.gd). Its own app id and name, so it
# installs beside the real game with its own save, and it never reports to Mavuly.
if [ "${1:-}" = "demo" ]; then
  sed -i -e 's|^custom_features=.*|custom_features="demo"|' \
         -e 's|^package/unique_name=.*|package/unique_name="com.danfoempire.game.demo"|' \
         -e 's|^package/name=.*|package/name="Danfo Empire Demo"|' export_presets.cfg
  export_one demo true true
  echo "Install it beside the game, start the phone's screen recorder, then open Danfo Empire Demo."
  exit 0
fi

export_one 32bit true false
export_one 64bit false true
export_one universal true true
echo "Copy one APK to the phone (USB file transfer, Drive or WhatsApp) and open it to install."
