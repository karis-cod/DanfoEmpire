---
name: build-apk
description: Export a Danfo Empire debug APK, confirm it exists, report its size, and give the adb install command. Use when asked to build, export, or make an APK.
---

# Build APK

1. Run `bash scripts/smoke.sh`. Do not build if it fails.
2. Run `bash scripts/build_apk.sh`.
3. If the export fails, quote the shortest decisive error line. Common causes: missing Android export templates, wrong JDK or SDK path, missing debug keystore (Team Guide section 4).
4. Report the APK path and size, and the install command: `adb install -r build/danfo-empire-debug.apk`.
5. Never commit the APK. Release APKs go on a GitHub Release.
