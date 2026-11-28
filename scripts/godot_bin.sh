#!/usr/bin/env bash
# Prints the path of the Godot 4.7.2 binary. Sourced by the other scripts.
# Set GODOT to your Godot console executable if it is not on PATH
# (for example in .claude/settings.local.json under "env").
find_godot() {
  if [ -n "${GODOT:-}" ] && [ -x "$GODOT" ]; then echo "$GODOT"; return 0; fi
  for name in godot godot4 Godot_v4.7.2-stable_win64_console.exe; do
    if command -v "$name" >/dev/null 2>&1; then command -v "$name"; return 0; fi
  done
  return 1
}
