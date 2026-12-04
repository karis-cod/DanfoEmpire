#!/usr/bin/env bash
# Headless smoke test. Used by the Claude Code Stop hook.
# Never add --debug or -d to a Godot call here: on Windows a parse error then
# stops at a debug> prompt and the engine hangs forever.
set -u
cd "$(dirname "$0")/.."
. scripts/godot_bin.sh

# Headless runs must not start the godot-mcp server: the open editor holds port 6550
# and the addon would log an ERROR line that fails the smoke test.
export GODOT_MCP_DISABLE_SERVER=1

if ! GODOT_BIN="$(find_godot)"; then
  echo "smoke: Godot not found. Set GODOT to the Godot 4.7.2 console executable" >&2
  echo "smoke: (in .claude/settings.local.json under env)." >&2
  exit 1
fi

# Run Godot headless. Fail on a non-zero exit OR an error line in the log,
# because a runtime SCRIPT ERROR still exits 0. Show only the last 40 lines.
gd() {
  local name="$1" secs="$2"; shift 2
  local out code
  out="$(timeout "$secs" "$GODOT_BIN" --headless --path . "$@" 2>&1)"; code=$?
  if [ "$code" -ne 0 ] || printf '%s\n' "$out" | grep -Eq '^(ERROR|SCRIPT ERROR)|Parse Error'; then
    printf '%s\n' "$out" | tail -n 40 >&2
    echo "smoke: FAILED: $name (exit $code)" >&2
    exit 1
  fi
}

# 1. Import first (a fresh clone otherwise reports a false "Could not find type").
gd import 120 --import

# 2. Parse-check every script. --check-only falsely fails scripts that use an
#    autoload, so once autoloads exist, run the parse gate scene instead.
if grep -q '^\[autoload\]' project.godot; then
  gd parse_gate 120 res://tools/parse_gate.tscn
else
  while IFS= read -r script; do
    gd "$script" 60 --check-only -s "$script"
  done < <(find . -name '*.gd' -not -path './.*' -not -path './addons/*' | sort)
fi

# 3. Data validation, then unit tests. Add the 20-day bot run here with the same gd call.
if [ -f tools/validate_data.gd ]; then gd validate_data 60 -s tools/validate_data.gd; fi
if [ -f tests/run_tests.tscn ]; then gd run_tests 60 res://tests/run_tests.tscn; fi
# 4. Edge cases (~20 s): every ending, fuel, card outcome, damaged save, screen Back/Pause.
if [ -f tools/edge_cases.tscn ]; then gd edge_cases 180 res://tools/edge_cases.tscn; fi

echo "smoke: OK"
