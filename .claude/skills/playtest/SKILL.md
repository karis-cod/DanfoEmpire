---
name: playtest
description: Run Danfo Empire on the desktop, play a scene or scenario, capture screenshots, and list UI problems against the mobile UI rules. Use when asked to playtest, check a screen, or see what the game looks like.
---

# Playtest (desktop)

The team's phones cannot use USB debugging, so Claude cannot drive or capture the phone. Claude playtests on the desktop. Humans test the APK on the phone (see step 6).

1. Run `bash scripts/smoke.sh`. Stop and report if it fails.
2. Pick the scene: the one the user names, or the main scene for a full run.
3. Capture frames with Godot's Movie Maker in a real window (never `--headless`, which draws nothing):
   `"$GODOT" --path . --resolution 1080x1920 --write-movie build/shots/<name>.png --fixed-fps 30 --quit-after 90 res://<path>.tscn`
   This writes numbered PNGs (`<name>00000000.png` …). Read the last frame, plus earlier frames for animations. Raise `--quit-after` to reach later moments.
4. If a desktop playtest MCP is installed (see CLAUDE.md), use it for input, game state and screenshots instead of step 3.
5. Check each screen against `.claude/rules/ui-mobile.md` and `docs/DESIGN.md`. Report one line per problem: screen, what is wrong, which rule it breaks. Do not fix anything unless asked.
6. Phone check (human): build with the `build-apk` skill, copy the APK to the phone (USB file transfer, Google Drive or WhatsApp), install it, and play. Give the human a short checklist for what to look at: touch target size, text size, notch overlap, FPS feel, Back button.
7. Delete `build/shots/` when done; it is not committed.
