# Danfo Empire

Mobile game (Godot 4.7.2, typed GDScript, Android APK, portrait) for the Mavuly Hackathon 2026.
Pitch: run a Lagos danfo for one week without going broke, losing your passengers, or losing your bus.
Team: Jacob (systems, gameplay scenes, builds) and Karris (UI, content, art, testing). Each prompts their own Claude Code session.

## Hard rules
- Build window is 30 Nov to 6 Dec 2026. No gameplay code before 30 Nov unless both teammates confirm the organizers allow it.
- Submission due 6 Dec 2026, 11:59 PM WAT: public GitHub repo, demo video (MP4/WebM/MOV, max 300 MB), name, description.
- AI-assisted coding is allowed by the organizers only if the team member does the prompting. Never commit or push on your own initiative.
- Commit small and often with clear messages ("Add Oshodi route data", not "update").
- Never add `Co-Authored-By:`, `Claude-Session:` or any other AI attribution lines to commit messages or PR descriptions.
- Never commit `.godot/`, keystores, `export_credentials.cfg`, or anything with a password.
- Log every external asset in `CREDITS.md`. No assets with unclear licences.
- PG content. Fictional names for officials. No real politicians, brands or named people.
- Respect file ownership (Team Guide section 7). Ask before editing the other person's area.

## Judging criteria (build to these)
1. Would people actually play it?  2. Understandable quickly?  3. Runs without breaking?  4. Reason to replay?

## Commands
- Smoke test (also the Stop hook): `bash scripts/smoke.sh`
- Validate data: `godot --headless --path . -s tools/validate_data.gd`
- Balance sim: `godot --headless --path . -s tools/balance_sim.gd`
- Debug APK: `bash scripts/build_apk.sh`, then `adb install -r build/danfo-empire-debug.apk`
- Godot is not on PATH: set `GODOT` to the console executable in `.claude/settings.local.json` under `env`.

## Conventions
- Three layers: `data/*.json` (content and every number), `src/systems/` (pure logic, no nodes), `src/ui/` + `src/scenes/` (screens).
- Systems never call each other directly; use `EventBus` signals. Screens never change `GameState` directly.
- Money is always `int` naira. All randomness goes through `Rng`.
- Signal and function names in `docs/ARCHITECTURE.md` are a contract. Change them only with both teammates.
- One main action per screen. Touch targets at least 48dp. Main action in the lower third.
- Finish every task by running the smoke test. If it fails, fix it before reporting done.

## Read these
@docs/PRD.md
@docs/ARCHITECTURE.md
@docs/DESIGN.md
@docs/TASKS.md
