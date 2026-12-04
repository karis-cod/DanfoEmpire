# Danfo Empire

Mobile game (Godot 4.7.2, typed GDScript, Android APK, portrait) for the Mavuly Hackathon 2026.
Pitch: run a Lagos danfo for one week without going broke, losing your passengers, or losing your bus.
Developer: Hero, solo (systems, screens, content, art, builds, testing). Hero prompts the Claude Code session.

## Hard rules
- Build window is 30 Nov to 6 Dec 2026. No gameplay code before 30 Nov unless the organizers allow it.
- Submission due 6 Dec 2026, 11:59 PM WAT: public GitHub repo, demo video (MP4/WebM/MOV, max 300 MB), name, description.
- AI-assisted coding is allowed by the organizers only if the developer does the prompting. Never commit or push on your own initiative.
- Commit small and often with clear messages ("Add Oshodi route data", not "update").
- Never add `Co-Authored-By:`, `Claude-Session:` or any other AI attribution lines to commit messages or PR descriptions.
- Never commit `.godot/`, keystores, `export_credentials.cfg`, or anything with a password.
- Log every external asset in `CREDITS.md`. No assets with unclear licences.
- PG content. Fictional names for officials. No real politicians, brands or named people.

## Judging criteria (build to these)
1. Would people actually play it?  2. Understandable quickly?  3. Runs without breaking?  4. Reason to replay?

## Commands
- Smoke test (also the Stop hook): `bash scripts/smoke.sh`
- Validate data: `godot --headless --path . -s tools/validate_data.gd`
- Balance sim: `"$GODOT" --headless --path . res://tools/balance_sim.tscn` (add `-- --runs=200 --bots=casual,best`). Runs as a scene so autoloads exist.
- Edge cases: `"$GODOT" --headless --path . res://tools/edge_cases.tscn` (add `-- --only=fuel` or `-- --verbose`). Prints one FAIL line per broken case; exits 1 if any.
- Unit tests: add `check_*` functions to `tests/run_tests.gd`; `smoke.sh` runs it.
- APKs: `bash scripts/build_apk.sh` makes `build/danfo-empire-64bit.apk` (most phones, 27 MB), `-32bit.apk` (Android Go and old phones) and `-universal.apk` (both, twice the size). Copy one to the phone and open it. The phones cannot use USB debugging, so never rely on `adb`.
- Desktop screenshot: `"$GODOT" --path . --resolution 540x960 --write-movie build/shots/x.png --fixed-fps 30 --quit-after 90 res://<scene>.tscn` (real window, never `--headless`).
- Godot is not on PATH: set `GODOT` to the console executable in `.claude/settings.local.json` under `env`.

## Conventions
- Three layers: `data/*.json` (content and every number), `src/systems/` (pure logic, no nodes), `src/ui/` + `src/scenes/` (screens).
- Systems never call each other directly; use `EventBus` signals. Screens never change `GameState` directly.
- Money is always `int` naira. All randomness goes through `Rng`.
- Signal and function names in `docs/ARCHITECTURE.md` are a contract. Change them on purpose and update the doc in the same change.
- One main action per screen. Touch targets at least 48dp. Main action in the lower third.
- Finish every task by running the smoke test. If it fails, fix it before reporting done.
- Never write `uid://` values by hand, and never rename or move files outside the Godot editor. Commit `.uid` and `.import` files; ignore only `.godot/`.
- A parse check is not a run: any change the player sees needs a desktop screenshot (playtest skill) before it is called done.
- Tool scripts (`extends SceneTree`) do their work in a helper called from `_init()`, then call `quit()`. A runtime error then still quits, and `smoke.sh` catches the `SCRIPT ERROR` line in the log.
- Never pass `--debug` or `-d` to Godot in scripts: on Windows a parse error then hangs forever.

## Tools Claude can use
- `godot-lsp` MCP (minimal-godot-mcp 0.1.9, `.mcp.json`): live GDScript diagnostics and the Godot console. Needs the Godot editor open on this project (LSP port 6005). Use `get_diagnostics` after editing a script.
- `godot-mcp` MCP (satelliteoflove 4.3.0, addon in `addons/godot_mcp`, enable it in Project Settings > Plugins): run the game, freeze and step the game clock, send input, read state as JSON, take screenshots. Needs the editor open. Use it for desktop playtests. Its game bridge does nothing outside the editor debugger; remove `MCPGameBridge` from autoloads before the final APK export.
- Context7 plugin: up-to-date Godot 4.7 docs. Check an API there before using one you are not sure exists in 4.7.
- Godot skills in `.claude/skills/godot-*` (from awesome-gamedev-agent-skills, pinned; see `.claude/third_party/`). Their commands say `godot`: use `"$GODOT"` instead.
- No `adb`: the phones cannot use USB debugging. Playtest on the desktop (playtest skill); humans test the APK on the phone.

## Read these
@docs/PRD.md
@docs/ARCHITECTURE.md
@docs/DESIGN.md
@docs/TASKS.md
