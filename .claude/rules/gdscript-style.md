# GDScript style

- Godot 4.7.2, typed GDScript everywhere: typed variables, parameters and return values.
- One responsibility per script. Systems in `src/systems/` have no nodes and no UI; they are testable headless.
- Systems talk through `EventBus` signals, never by calling each other.
- UI calls one system function per tap and updates from signals. UI never writes `GameState`.
- No magic numbers: read values from `data/*.json`.
- Money is `int`. Randomness only through `Rng` (no `randi()` / `randf()` elsewhere).
- Names: `snake_case` for files, functions and variables; `PascalCase` for classes and nodes; signals in past tense (`day_ended`).
- Keep the signal and function names from `docs/ARCHITECTURE.md` exactly.
- Handle bad input safely: empty or corrupted save files must never crash the game.
- Run `bash scripts/smoke.sh` after every change.
