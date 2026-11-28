#!/usr/bin/env bash
# Headless smoke test. Used by the Claude Code Stop hook.
# Today: imports all resources and parse-checks every GDScript file.
# From 30 Nov: also runs tools/validate_data.gd, the tests in tests/, and a
# 20-day bot run (see docs/ARCHITECTURE.md section 12).
set -u
cd "$(dirname "$0")/.."
. scripts/godot_bin.sh

if ! GODOT_BIN="$(find_godot)"; then
  echo "smoke: Godot not found. Set GODOT to the Godot 4.7.2 console executable. Skipping." >&2
  exit 0
fi

fail() { printf '%s\n' "$2" >&2; echo "smoke: FAILED: $1" >&2; exit 1; }

# 1. Import resources. Fails on broken files or missing dependencies.
out="$(timeout 120 "$GODOT_BIN" --headless --path . --import 2>&1)" || fail "import" "$out"
printf '%s\n' "$out" | grep -Eq '^(ERROR|SCRIPT ERROR)' && fail "import" "$out"

# 2. Parse-check every script.
while IFS= read -r script; do
  out="$(timeout 60 "$GODOT_BIN" --headless --path . --check-only -s "$script" 2>&1)" \
    || fail "$script" "$out"
done < <(find . -name '*.gd' -not -path './.godot/*' -not -path './addons/*' | sort)

# 3. Data validation (exists from build Day 1).
if [ -f tools/validate_data.gd ]; then
  out="$(timeout 60 "$GODOT_BIN" --headless --path . -s tools/validate_data.gd 2>&1)" \
    || fail "tools/validate_data.gd" "$out"
fi

echo "smoke: OK"
