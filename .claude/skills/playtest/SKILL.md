---
name: playtest
description: Boot Danfo Empire headless or on a connected Android phone, play a scripted scenario, capture screenshots, and list UI problems against the mobile UI rules. Use when asked to playtest, check a screen, or test on the phone.
---

# Playtest

1. Run `bash scripts/smoke.sh`. Stop and report if it fails.
2. If `adb devices` lists a phone, build with `bash scripts/build_apk.sh` and install with `adb install -r build/danfo-empire-debug.apk`. Otherwise run the game on the desktop.
3. Play the scenario the user names. If none is named, play Day 1: pick a route, serve every passenger, make every event choice, reach Evening.
4. Capture a screenshot of each screen (`adb exec-out screencap -p > build/shot_<screen>.png` on a phone).
5. Check each screen against `.claude/rules/ui-mobile.md` and `docs/DESIGN.md`.
6. Report one line per problem: screen, what is wrong, which rule it breaks. Do not fix anything unless asked.
