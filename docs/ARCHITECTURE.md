# Danfo Empire: Architecture

How the code is organised, and the interfaces the screens connect to. Hero owns this file.
Nothing here is gameplay code. Function and signal names are a contract: change them on purpose and update this file in the same change.

## 1. Stack [DECIDED]

| Piece | Choice |
|---|---|
| Engine | Godot 4.7.2 stable, standard build (not .NET). |
| Language | GDScript, typed |
| Renderer | Mobile |
| Target | Android APK, arm64-v8a and armeabi-v7a (Android Go phones are 32-bit) |
| Screen | Portrait, 1080×1920 base, stretch mode `canvas_items`, aspect `expand`; test 16:9 and 20:9 |
| Saves | Local JSON on the phone |
| Network | Only the Mavuly Hackathon session tracker (`Mavuly` autoload, Android only). No ads, no analytics, no accounts. |

## 2. Three layers

1. **Data** (`data/*.json`): content and every number. No numbers hard-coded in scripts.
2. **Systems** (`src/systems/`): pure game logic. No nodes, no UI, testable headless.
3. **UI** (`src/ui/`, `src/scenes/`): shows state and sends taps to systems.

Each layer only talks to the one next to it. Systems never call each other directly: they talk through `EventBus` signals.

## 3. Folder layout

```
data/            events.json, passengers.json, routes.json, upgrades.json, meter_effects.json, crew.json, tips.json, game.json
src/autoload/    game_state.gd, event_bus.gd, save_store.gd, rng.gd, audio_bus.gd, contrast.gd, mavuly.gd
src/systems/     change.gd, meters.gd, day_loop.gd, passengers.gd, events.gd, shop.gd
src/ui/          main_menu, morning, shop, evening, run_end, settings, pause, crew, guide, tips, hud, ui (theme)
src/scenes/      route, event_card
tests/           worked examples from docs/RULES.md as tests
tools/           validate_data.gd, balance_sim, edge_cases (scenes)
scripts/         smoke.sh, build_apk.sh
```

## 4. Autoloads

| Autoload | Job |
|---|---|
| `GameState` | The current run: day, cash, meters, flags, owned upgrades, route. The only place run state lives. |
| `EventBus` | Signals only. No logic. |
| `SaveStore` | Load and save JSON. Survives an empty or corrupted file. |
| `Rng` | The only source of randomness. Seedable for the daily route. |
| `AudioBus` | Plays short sounds by name (`tap`, `coin`, `error`, `horn`). Applies the `sound` setting. |
| `Contrast` | High-contrast mode: a full-screen filter on top of every scene, on when the `high_contrast` setting is on. |
| `Mavuly` | Hackathon user tracking, Android only: `session-start` on launch, `heartbeat` every 30 s while the app is in front (paused in the background). Fails silently offline. Settings in `game.json` `mavuly`. Talks to no other system. |
| `Demo` | Demo video autopilot, only in the demo APK (`bash scripts/build_apk.sh demo`, custom feature `demo`) or with `-- --demo`: plays `docs/DEMO_SCRIPT.md` by itself with real taps and a finger dot. Own save (`user://demo_save.json`), fixed seed (`Rng.fixed_seed`), and set passengers and cards through `GameState.script_types` / `script_cards`. Script in `data/demo.json`. Does nothing in normal builds. |

## 5. EventBus signals [PROPOSED contract]

```gdscript
# run and day flow
signal run_started(seed: int, is_daily: bool)
signal day_started(day: int, route_id: String)
signal stop_started(stop_index: int, stop_count: int)
signal stop_arrived(crowd: int, seats_free: int)  # added 2 Dec: at the stop, waiting for the fare call
signal fuel_ran_out(cost: int)              # added 2 Dec: empty tank, roadside fuel bought
signal stop_cleared(stop_index: int)        # added 1 Dec
signal day_ended(ledger: Dictionary)        # {"earned": int, "spent": int, "lines": [{"id": "fares", "amount": int}, ...]}
signal run_ended(reason: String)            # see section 8

# meters
signal cash_changed(old_value: int, new_value: int)
signal meter_changed(meter: String, old_value: int, new_value: int)   # "goodwill" | "bus" | "park"
signal meter_in_danger(meter: String)

# passengers and change
signal passenger_arrived(passenger: Dictionary)
signal change_updated(given: Array[int], due: int)
signal passenger_served(result: String)     # "exact" | "overpaid" | "rejected_fake" | "accepted_fake"
signal passenger_left(passenger_id: String) # patience ran out

# event cards
signal event_card_requested()               # added 2 Dec: DayLoop asks Events for a card between two stops
signal event_card_shown(card_id: String)
signal event_choice_made(card_id: String, choice_index: int, effects: Dictionary)

# shop, unlocks, settings
signal upgrade_bought(upgrade_id: String)
signal unlock_bought(unlock_id: String)
signal settings_changed(key: String, value: Variant)
```

UI rule: screens listen to signals to update, and call one system function per tap. Screens never change `GameState` themselves.

## 6. System functions the UI calls [PROPOSED contract]

| System | Function | Called by |
|---|---|---|
| `day_loop.gd` | `start_run(is_daily: bool, bus_type := "classic", driver := "sola")`, `choose_route(route_id: String, fill := 0)` (fill = tank level to buy up to), `fuel_need(route_id) -> int` (per leg), `next_day()` | Crew screen (via Route), Morning, Evening |
| `passengers.gd` | `call_fare(call: String, squeeze := false)` ("cheap" / "normal" / "high"), `preview(call) -> {board, extra, fare}` | Route scene (fare call panel) |
| `change.gd` | `add_note(value: int)`, `remove_note(value: int)`, `reject_note()`, `collect()` (exact payers) | Route scene |
| `passengers.gd` | `grant_discount()`, `refuse_discount()` | Route scene (Student) |
| `passengers.gd` | `tick(delta: float)`: patience and the gap between passengers (added 1 Dec) | Route scene `_process`, tests, balance sim |
| `events.gd` | `choose(choice_index: int)`, `can_afford(choice_index: int) -> bool`, `visible_choices() -> Array[int]` (hides upgrade choices you do not own) | Event card scene |
| `shop.gd` | `buy(upgrade_id: String) -> bool` (next level), `can_buy(...)`, `next_price(...) -> int`, `paint(paint_id) -> bool`, `can_paint(...)` | Shop |
| `SaveStore` | `tip_seen(id) -> bool`, `mark_tip(id)`, `reset_tips()` (first-time tips, `data/tips.json`) | Tips, How to play |
| `SaveStore` | `reputation() -> int`, `is_unlocked(id, cost) -> bool`, `unlock(id, cost) -> bool`, `rep_earned` | Crew screen, Run end |
| `SaveStore` | `has_run() -> bool`, `load_run() -> bool` (Continue) | Main menu |
| `SaveStore` | `take_loaded() -> bool`: true once after Continue, so the scene resumes | Route scene |
| `day_loop.gd` / `events.gd` | `resume() -> String` (the phase) / `resume()` (re-shows the saved card) | Route scene, after `take_loaded()` |
| `SaveStore` | `clear_run()` (Quit run), `best_day() -> int` and `new_best` (run end), `get_setting(key, default)` | Pause, Run end, Settings |
| `SaveStore` | `request_daily()` / `take_daily() -> bool` (Daily route button), `daily_best() -> {day, cash}` (today's best, replays allowed) | Main menu, Route scene, Run end |
| `day_loop.gd` | `repair() -> bool`, `can_repair()` (Morning mechanic) | Morning |
| `shop.gd` | `service() -> bool`, `can_service()` (Full service) | Shop |

Systems change cash and meters only through `GameState.apply(effects: Dictionary)` (same shape as event card `effects`). It clamps meters and emits `cash_changed` / `meter_changed`. `Meters` listens and ends the run. Upgrade effects are read where they apply with `GameState.upgrade_mod(key)`, the sum of that key over owned upgrades' `mods` in `upgrades.json`. Upgrades have 3 levels (`GameState.upgrades` is id -> level). Systems read every effect through `GameState.mod(key)` = upgrade mods + meter level mods + the bus, driver and paint mods (`data/crew.json`, paints in `upgrades.json`). Meter levels: `GameState.meter_mod(key)` sums the `mods` of the levels in `meter_effects.json` that are on now; `GameState.meter_levels()` lists them for the screens.

Each morning `DayLoop` picks the weather (`game.json` "weather", `GameState.weather`): its mods go into `GameState.day_mods` for the day (`fare_pct`, `patience_pct`, `extra_riders`, card weights) and fuel scarcity raises `fuel_price`. Cards may carry `"routes"` (only on those routes) and `"max_fuel"` (only with that much fuel or less). A card with `"music"` (a sound name) starts that song quietly when it shows; its choice with `"louder": true` turns it up; Continue on the card fades it out (`AudioBus.stop_clip()`). An outcome with `"music": "blow"` cuts the song with a speaker pop, `"stop"` fades it off (passed on as `effects["music_stop"]` 2 / 1, which `GameState.apply` ignores). Flow between stops: on `stop_cleared`, `DayLoop` either starts the next stop or (3 to 5 times a day, never more than the gaps between stops, `cards_per_day` in `game.json`) emits `event_card_requested`. `Events` picks a card and emits `event_card_shown`; after `choose()` it emits `event_choice_made` and `DayLoop` starts the next stop. The Route scene pauses `Passengers.tick` while the card is on screen. A stop: the drive burns fuel (`GameState.fuel`; empty = roadside fuel at `roadside_mult`), riders whose stop it is get off (`GameState.onboard` holds each rider's stop), the crowd gathers and `stop_arrived` fires; nobody boards until `call_fare`. Seats come from the bus (`crew.json` `seats`). The owner's `delivery` is paid as the last stop clears; a miss adds to `GameState.owner_strikes`, and `Meters` ends the run (`owner_took_bus`) at `owner_strikes` in `game.json`. Ledger line ids: `fares`, `change_lost`, `fuel`, `roadside_fuel`, `cards`, `delivery`; `earned − spent` is exactly the day's cash change. `Data.load_file(name)` / `Data.find(file, list_key, id)` read `data/*.json`.

## 7. Money and change rules

- **Money is always `int` naira.** Never `float`.
- Note values: 50, 100, 200, 500 (paid notes can be larger, for example 1000).
- `change.gd` and its rules are written from `docs/RULES.md` with worked examples. Every example becomes a test in `tests/`.
- Must handle: exact change, overpaying, and the case where the change cannot be made with the notes available.

## 8. Meters and run end

- After every change: clamp Goodwill, Bus and Park to 0..100.
- Checked immediately after each change: Bus = 0, Goodwill = 0, Park = 0, Park = 100.
- Checked at the end of each day: Cash below the debt limit.
- **[OPEN]** If two endings trigger at the same moment, which wins? Proposed order: Bus, Goodwill, Park 0, Park 100, Cash. To confirm in `docs/RULES.md`.
- `run_ended(reason)` reasons: `broke`, `owner_took_bus`, `no_goodwill`, `bus_dead`, `park_locked_out`, `park_takeover`, `week_complete`.

## 9. Data files

Content only. Adding a card or upgrade must never need code. `tools/validate_data.gd` checks every file on each smoke test.

Example entry, `data/events.json` (shape only, numbers are placeholders). Each choice has a `cost` (cash paid up front, the only thing checked for "Not enough cash"), karma `set_flags`, and 3 weighted `outcomes`; `Events.choose` rolls one. Cards with `requires_flags` are karma follow-ups (once a run). A base card repeats only after `card_repeat_after` (70%) of the other base cards have shown.

```json
{
  "id": "park_dues",
  "title": "Park dues",
  "text": "A tout blocks your door. \"Oga, settle the park first.\"",
  "icon": "tout",
  "weight": 10,
  "requires_flags": [],
  "choices": [
    { "label": "Negotiate ₦200", "cost": 200, "set_flags": ["haggled_tout"], "outcomes": [
      { "weight": 6, "effects": { "park": -3 }, "result": "He takes ₦200 and gives you a long look." },
      { "weight": 3, "effects": { "park": 1 }, "result": "He laughs. Fine." },
      { "weight": 1, "effects": { "park": -6, "bus": -2 }, "result": "His friends kick your door." }
    ] }
  ]
}
```

Similar shapes: `passengers.json` (type, patience, fare range, note rules), `routes.json` (stops, fare range, hazards, unlock cost), `upgrades.json` (price, effect key, value).

## 10. Randomness and the daily route

- All randomness goes through `Rng`. No `randi()` or `randf()` anywhere else.
- Daily seed: hash of the date string `YYYY-MM-DD` (local date).
- The same seed must give the same run on two phones. Check this on two phones on Day 5.

## 11. Saves

- One file: `user://save.json` = `{"run": {...}, "meta": {...}}`. `run` is `GameState.to_dict()` plus the `Rng` state (as a string: JSON numbers lose bits). `meta` outlives runs: `best_day`, `settings` (later: reputation, unlocks).
- `SaveStore` saves itself on signals: `run_started`, `stop_started`, `event_card_shown`, `day_ended`, `upgrade_bought`; `settings_changed` saves `meta`. On `run_ended` it records the best day and deletes the run. Nobody else writes the file.
- Continue resumes exactly: `GameState.phase` is `morning`, `route` (restart `GameState.stop`), `card` (same `card_id`, no reroll) or `evening`. The day's progress (`stop`, `card_after`, `ledger`, `day_start`, `cards_seen`) lives in `GameState` for this.
- An empty, missing or corrupted file must not crash: fall back to a fresh state.
- Write to a temp file, then rename, so a killed app cannot leave half a file.

## 12. Tests and tools

| Command | What it checks |
|---|---|
| `scripts/smoke.sh` | Boots headless, validates data, runs 20 simulated days with a bot, fails on any error or soft-lock |
| `godot --headless -s tools/validate_data.gd` | Data file format |
| `godot --headless --path . res://tools/balance_sim.tscn` | Runs per bot style (casual, greedy, cautious, random, best) against the targets in PRD section 15; also lists dominant card choices and how each first upgrade does |
| `godot --headless --path . res://tools/edge_cases.tscn` | 1,000+ edge cases through the real systems and the Route scene: endings, fuel, every card outcome, shop, crew, weather grid, Continue and damaged saves, daily route, screens |
| `scripts/build_apk.sh` | 32-bit, 64-bit and universal APKs (one CPU type each halves the size) |

## 13. Performance budget

Steady 60 FPS on a low-end Android phone. Flat shapes, few draw calls, few particles, small audio files. Test on a real phone every build day.
