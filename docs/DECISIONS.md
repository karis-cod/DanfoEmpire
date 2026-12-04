# Danfo Empire: Decisions log

One entry per decision, newest at the bottom. Record what was decided, why, and who agreed. Balance changes also go here with the simulator result.

Format:

```
## YYYY-MM-DD: short title
Decision: ...
Why: ...
Agreed by: ...
```

---

## 2026-11-21: Not a driving game
Decision: Danfo Empire is a people-and-consequences management game, not a driving game.
Why: Several danfo driving games already exist (Lagos Run, ChopUp's Danfo series, Gidi Run). Telling the story through conductors, touts and officials sets us apart.
Agreed by: Hero

## 2026-11-22: Godot 4.7.2 with GDScript, Android APK
Decision: Godot 4.7.2 stable (standard build), GDScript, Mobile renderer, Android APK. Fallback is Phaser + Capacitor, only if decided by 29 Nov.
Why: Plain-text scenes and scripts work well with git and Claude Code; built-in Android export; light renderer for low-end phones.
Agreed by: Hero

## 2026-11-22: AI-assisted coding is allowed
Decision: We use Claude Code. Hero prompts the session.
Why: The organizers confirmed in writing that AI-assisted coding is allowed if the developer does the prompting. Keep that email.
Agreed by: Hero (organizers' email)

## 2026-11-22: No gameplay code before 30 Nov
Decision: Until 30 Nov, only setup, planning, docs and design sketches.
Why: The organizers have not said whether work may start early.
Agreed by: Hero

## 2026-11-22: Money is whole naira
Decision: All money is stored and calculated as `int` naira. No floats.
Why: Floats cause rounding bugs in change-giving.
Agreed by: Hero

## 2026-11-23: Simple screens, one main action each
Decision: The first screen sketch was too busy. The approved version has one main action per screen: route choice starts the day; one passenger at a time with "Give ₦X" as the headline; Evening shows one profit number and one button.
Why: The judges ask "can someone understand it quickly?". The dense version had too much to take in.
Agreed by: Hero

## 2026-11-23: Proposed cuts
Decision (proposed): Shop hidden on Day 1, opens from Day 2. No Undo button (tap a given note to take it back). Reject button only for fake notes. Ledger shows earned and spent only (details on tap). Unlocks shown at the end of a run. Save & Quit moves to a pause menu.
Why: Follows from the "one main action" rule.
Agreed by: pending

## 2026-12-01: Day 2 systems and draft content
Decision: Added `meters.gd`, `day_loop.gd`, `passengers.gd` and a `Data` loader. New signal `stop_cleared(stop_index)` and `Passengers.tick(delta)` (patience needs a clock; systems have no nodes). Systems change state only through `GameState.apply(effects)`. Placeholder numbers in `data/game.json` (start meters, debt limit 5,000, danger at 20). Hero drafted `data/routes.json`, `data/passengers.json` and the matching `docs/COPY.md` lines.
Why: Day 2 needs a full route with meters and run end. Contract signals had no way to say a stop was finished.
Agreed by: Hero.

## 2026-12-02: Day 3 event cards, shop and ledger
Decision: 12 base event cards plus 4 follow-ups (set by flags, once a run) in `data/events.json`; 2 to 3 cards a day between stops, never after the last stop. New signal `event_card_requested()` so `DayLoop` can hand over to `Events` without calling it. A card choice that costs cash needs that cash in hand; every card has a no-cash choice and every choice costs something (checked by the unit tests). Five upgrades in `data/upgrades.json` with `mods` read through `GameState.upgrade_mod(key)`: Seat covers +1 on each Goodwill gain, Engine tune cuts breakdown card weight by 75%, Loud horn +1 rider a stop and −2 Goodwill a day, Spare tyre absorbs the next Bus hit from a card then is used up, Cash box halves overpaid change. Shop opens from the Morning screen on Day 2. The day ledger has lines `fares`, `change_lost`, `fuel`, `cards`; Evening shows earned and spent with the lines behind a tap.
Why: Day 3 plan. Signal keeps systems decoupled; the no-cash choice means a player in debt is never stuck on a card.
Agreed by: Hero. Prices and card numbers are placeholders until the balance sim (Day 5).

## 2026-12-02: Event cards round 2: random outcomes, karma, repeat rule
Decision: 24 base cards and 26 karma follow-ups in `data/events.json`. Each option rolls one of 3 weighted outcomes (one tap, no second decision). Every base option sets one of 26 karma flags (`bribed`, `kind`, `reckless`, `careful`, ...); each flag has one follow-up card that helps or hurts later, once a run. A base card does not repeat until 70% of the other base cards have shown since (`card_repeat_after` in `game.json`). Choice `cost` is cash paid up front and is the only thing checked for "Not enough cash"; outcome effects can still cost cash (a risk). Bribery outcomes always cost something. Route screen changes: "Money in the middle" layout with 2x2 notes; travel loading screen between stops; 7 routes, 3 offered each morning.
Why: Playtest feedback: more cards, outcomes that are not fixed, decisions that come back ("karma"), no repeats, notes too low, hard to see what passengers ask for.
Agreed by: Hero. Card numbers are placeholders until the balance sim.

## 2026-12-02: UI overhaul, "Sign-writer" look, Compatibility renderer
Decision: Direction A "Sign-writer" from `docs/research/ui-overhaul.md`: Danfo font (Afrotype, OFL) for big numbers and titles, Baloo 2 for text (both trimmed to the characters used, 92 KB together); raised buttons (darker bottom edge, no blur); Ink outlines on cards; three contrast fixes (Muted #6A5B4A, Good-light #5BD69A and Bad-light #FF7A6B on dark). One theme built in code (`src/ui/ui.gd`, saved to `src/ui/theme.tres` by `tools/build_theme.gd`) with variations: Primary (default), Secondary, Danger, Good, Choice, Chip, Flat buttons; Display, Headline, Title, Caption, OnDark labels; Card, Sheet, Bubble panels. Screens sit below a fixed top bar (`Ui.below_hud`) and keep clear of notches and gesture bars (`Ui.safe`); the route screen is a column (street, then the sheet), so tall phones get more street. Images: own flat SVG art (danfo in 3 tintable layers, 5 passengers, a Lagos bus stop) and 26 game-icons.net icons (CC BY 3.0, credited). Renderer switched from Mobile to Compatibility (OpenGL), for Android Go phones.
Why: The player asked for a full UI overhaul that looks good on every phone, with images. A 26-minute research pass chose the fonts (₦ checked), colours and layout. Checked on desktop at 16:9, 20:9, 21:9 and 3:4.
Agreed by: Hero. `src/ui/theme.tres` is generated: change `src/ui/ui.gd` and run `tools/build_theme.gd`.

## 2026-12-02: Tutorial = first-time tips + How to play guide
Decision: Two parts. (1) First-time tips: a short bubble the first time each thing happens (crew, morning, shop, fare call, squeeze, change, exact, student, fake, card, upgrade choice, evening, owner strike, meter danger, empty tank); the game waits until "Got it"; seen tips are saved in meta. (2) A "How to play" guide on the main menu with one section per mechanic and meter, and "Show first-time tips again". Text in `data/tips.json`, numbers filled from `game.json`.
Why: The player asked for a full tutorial of every mechanic; the PRD says no tutorial wall, so the tips teach while playing and the guide is optional. Chosen by Hero ("Both").
Agreed by: Hero.

## 2026-12-02: Run the bus, not just give change
Decision: Each stop the conductor calls the fare (Cheap −25% / Normal / High +40%, `game.json` `fare_calls`): higher fares mean fewer of the waiting crowd board and they are less patient; Cheap fills the bus and gives Goodwill. Seats are limited per bus (`crew.json` `seats`); riders get off at their stop, and extra riders can be squeezed in (Bus wear, officer cards likelier today). About 40% of riders pay exact: one tap on Collect. Fuel is a tank of 100 units, filled each morning to any level with a slider at a daily price; an empty tank on the road means roadside fuel at twice the price. Every evening the bus owner takes his delivery (`crew.json` `delivery`); three missed deliveries and he takes the bus back (new run end `owner_took_bus`).
Why: Playtest: the game felt like "fare minus change" subtraction, not managing a bus. The player chose all four (fare call, loading, owner's delivery, fuel tank), kept change-giving but faster, the fare called at every stop, and 3 strikes for the owner.
Agreed by: Hero. Numbers are placeholders until the balance sim.

## 2026-12-02: Crew, upgrade levels, paint and reputation
Decision: Before Day 1 the player picks a bus and a driver for the whole week ("Your crew" screen, `data/crew.json`): 4 buses, 4 drivers, each with a start bonus and week-long mods; 2 of each are open, the others unlock with reputation (10 per day survived, +30 for finishing the week, spent on the crew screen). The shop (Day 2+) sells each upgrade in 3 levels (Now / Next shown, "LEVEL 2!" on buying) and paint jobs (one at a time, each with an effect, shown on the bus). Every upgrade adds a special green choice to one card (Spare tyre on Flat tyre, Engine tune on Engine breakdown, Loud horn on Rival conductor, Cash box on Change dispute, Seat covers on Passenger faints); higher levels make its best outcome likelier. The Spare tyre no longer takes hits by itself: you carry 1 to 3 and use one on the flat-tyre card. All effects go through `GameState.mod(key)` = upgrades + meter levels + bus, driver and paint.
Why: Playtest (a friend): upgrades felt bland; wanted customisation that changes play, not looks. The player chose: bus and driver once a week, paint and upgrades each day, some unlocks, 3 levels, shop from Day 2; and the spare tyre used on the tyre card.
Agreed by: Hero. All numbers are placeholders until the balance sim.

## 2026-12-02: Meter levels change how the game plays
Decision: Seven meter levels in `data/meter_effects.json` (Goodwill, Bus and Park at 70+ and 30 or less, plus Park 90+ as a warning). `GameState.meter_mod(key)` sums the mods of the levels that are on, like `upgrade_mod`. They change riders per stop, riders at stop 1 (Park), passenger patience, fake-note payers, trip time, bus wear, breakdown cards and tout cards. The player always sees why: every travel screen lists the levels that are on, the Route sheet says it (with a sound) when a meter crosses into a level, and an event card says "Park 20 (park trouble) made this more likely".
Why: Playtest feedback: the meters felt like background. NEXT.md 4.1.
Agreed by: Hero. Numbers are placeholders until the balance sim; watch for snowballing (low Goodwill means fewer riders and less cash).

## 2026-12-02: Save and load resume at the exact stop
Decision: Continue resumes exactly where the game was closed: the stop being played (it restarts from its first passenger), the event card on screen (the same card, no reroll), the evening, or the Morning. `SaveStore` saves by itself on EventBus signals: `run_started`, `stop_started`, `event_card_shown`, `day_ended`, `upgrade_bought`; it deletes the run on `run_ended`. The day's progress (`phase`, `stop`, `card_after`, `card_id`, `cards_seen`, `ledger`, `day_start`) moved into `GameState` so it can be saved, and the `Rng` state is saved too, so a resumed stop rolls the same passengers. The file also keeps `meta` (best day, settings) that outlives runs. A damaged or wrong-typed save never crashes: bad values keep their fresh value, and a bad stop or route replays the day from the Morning.
Why: Must item (PRD section 12). The player chose "exact stop" over "start of the day".
Agreed by: Hero.
## 2026-12-03: Phone playtest fixes, readable numbers, one line of text
Decision: Fixed the five phone bugs in `docs/NEXT.md` section 0 (roadside fuel fills for the rest of the trip at the same total cost; top bar sits right under a notch; fuel gauge in the top bar; finger scrolling in lists). Numbers and lines the player acts on ("Give ₦X", cash, evening profit, fare-call and card titles) moved from Danfo to Baloo 2 ExtraBold; Danfo stays for the logo, screen titles and bus slogan. Every tip, guide page, shop tile and crew or paint line is cut to one short line.
Why: On the phone the Danfo numbers were hard to read at a glance, and tips and the shop showed so much text at once that players could not tell what was happening.
Agreed by: Hero.

## 2026-12-03: Fuel cards fill the tank; running dry is shown
Decision: Event card effects can carry `"fuel"` (units into the tank, never past it). The fuel queue card now fills the tank: queue and skip +30 fuel paid at the pump (₦900, ₦1,100 at the dearer station, ₦1,200 when the attendant takes more), jerrycan +20 for its ₦800. Cards can set `"max_fuel"`: the fuel queue ("Fuel light is on") only shows with 30 fuel or less. Running dry is now shown in red on the travel screen and again under the first passenger.
Why: On the phone, paying ₦600 to skip the queue cost cash and Goodwill but gave no fuel, and an empty tank on the last leg looked like nothing happened (the message was hidden behind the travel screen, then wiped).
Agreed by: Hero. Numbers are placeholders until the balance simulator exists (`tools/balance_sim.gd` is not built yet).

## 2026-12-03: More cards, greyed locked items, roadside spare
Decision: `cards_per_day` goes from [2, 3] to [3, 5] (50% more; still capped by the gaps between stops, so 4-stop routes show 3). Locked or unaffordable items in the shop and on the crew screen are greyed out (`Ui.LOCKED`), with the price or "Unlock · N rep" still readable. Roadside fuel now adds `roadside_spare` (10) units on top of the legs left, so the tank never shows 0 right after buying; this costs a little more (10 units at twice the price).
Why: Hero's phone playtest: too few cards a day, locked things looked buyable, and after paying for roadside fuel the gauge still read 0.
Agreed by: Hero. Numbers wait for the balance simulator.

## 2026-12-03: Mavuly in-app session tracker (Option 2)
Decision: Added the `Mavuly` autoload. On Android only it calls the organisers' `session-start` endpoint when the game opens (SDK key + Android device id, with a stored random id as fallback) and `heartbeat` every 30 s while the game is in front; heartbeats pause while the app is in the background and resume on return. Offline or failed calls are silent and retried on the next tick. No opt-out toggle. The Android preset now has the INTERNET permission. Key, URL and timings live in `data/game.json` `mavuly`.
Why: The Mavuly User Traction Challenge counts genuine players through either a launch link or this in-app tracker; in-app tracking counts everyone who gets the APK directly. Android only so desktop playtests and the smoke test never add sessions.
Agreed by: Hero.

## 2026-12-04: Weather, daily route and polish
Decision: Each morning has one condition (`game.json` "weather"): Clear, Rain (fares +20%, riders less patient, rain card likelier), Rush hour (+1 rider a stop, fares +10%) or Fuel scarcity (fuel +50%, fuel queue likelier), shown as a chip on the Morning screen. Daily route: same seed for everyone on a date, Classic Danfo and Sola, replays allowed with the day's best kept, Share result copies a text to the clipboard. Meters: changes of 5 or more pop mid-screen, a one-line tip the first time each meter drops, and a red pulsing screen edge while any meter is in danger. Evening profit counts up and a small bus drives home. Three route-only cards: Obalende checkpoint, Mile 12 market day, Ikorodu long road. The pause button hides once the run is over.
Why: Polish for the judges' "would people play it" and "reason to replay" questions (PRD section 2), and the PRD's Should item for the daily route.
Agreed by: Hero. Weather numbers are placeholders until the balance simulator exists.

## 2026-12-04: Balance simulator and edge-case runner built; first balance result
Decision: `tools/balance_sim.tscn` plays whole weeks through the real systems with five bots (casual, greedy, cautious, random, best), with simulated reading and tapping time so patience matters. It reports win rate, last day reached, end reasons, the first upgrade bought, and cards with a choice that beats all others. `tools/edge_cases.tscn` runs 1,167 edge cases (part of `smoke.sh`) and found two save bugs, now fixed. No numbers changed yet.
First result (200 runs per bot, Classic Danfo + Sola, numbers as of 3 Dec):

| Bot | Win | Avg last day | Ends mostly by |
|---|---|---|---|
| casual | 52% | 6.6 | bus_dead 48% |
| greedy | 0.5% | 5.0 | bus_dead 89% |
| cautious | 100% | 7.0 | - |
| random | 99% | 7.0 | - |
| best | 100% | 7.0 | - |

Targets (PRD 15): casual lasts 4 to 5 days; best bots win 5 to 15%. The game is far too easy: cash never threatens (average end cash ₦12,000 to ₦22,000 against a ₦5,000 debt limit), only the Bus meter ends runs, and the mechanic and full service fix that. Upgrades: none dominates (every first pick wins about 99 to 100%). Cards with a choice that is best on every count: `rival_truce` "Shake on it", `reckless_report` "Apologise to the Chairman".
Why: Every number was a placeholder until the simulator existed (`.claude/rules/balance.md`).
Agreed by: pending Hero (tuning not started).

## 2026-12-04: Less Goodwill from serving, a bigger owner's delivery
Decision: Serving a passenger with exact change no longer adds Goodwill for regulars, students and big-note payers (+1 to 0); elders give +2 (was +3). Goodwill now comes from choices: Cheap fares, granting discounts, elders, cards. The owner's daily delivery rises by about 20%: Classic Danfo ₦1,800 (was ₦1,500), Long Body ₦2,150, Tokunbo ₦2,650, Rickety ₦1,450. Fuel prices unchanged.
Result (balance sim, 100 runs): casual Goodwill at day end averages 64 (was 93) and is 70+ on 36% of days (was 93%); casual cash at the end of the week ₦16,600 (was ₦22,800); best bot ₦12,900 (was ₦14,200). Win rates are still far above target (casual 64%, best 99%), so the game stays too easy; this change was only about Goodwill and a little cash.
Why: Hero: Goodwill was always high, and cash needed tightening "a tad".
Agreed by: Hero.
