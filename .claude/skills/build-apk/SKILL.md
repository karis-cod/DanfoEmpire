---
name: build-apk
description: Export a Danfo Empire debug APK, confirm it exists, report its size, and explain how to get it onto a phone. Use when asked to build, export, or make an APK.
---

# Build APK

1. Run `bash scripts/smoke.sh`. Do not build if it fails.
2. Run `bash scripts/build_apk.sh`.
3. If the export fails, quote the shortest decisive error line. Common causes: missing Android export templates, wrong JDK or SDK path, missing debug keystore (Team Guide section 4).
4. Report the APK path and size.
5. The phones cannot use USB debugging, so there is no `adb install`. Tell the user to copy `build/danfo-empire-64bit.apk` (or `-32bit.apk` for Android Go and old phones) to the phone (USB file transfer, Google Drive or WhatsApp), open it, and allow installs from unknown sources.
6. Never commit the APK. Release APKs go on a GitHub Release (`gh release create`).
