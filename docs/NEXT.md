# Danfo Empire: Next

Everything we have agreed to do but not built yet, with enough detail to pick any item up cold.
Written 2 Dec 2026 (build Day 3). Tick items off here as they land, and move decisions to `docs/DECISIONS.md`.

Order of work agreed so far: **feel first (done) → event cards (done) → passengers as people → the rest.**
Priority list for cutting is still PRD section 12: Must, then Should, then Stretch.

---

## 1. Event cards, round 2 (DONE 2 Dec, except route-only cards)
Built: 24 base cards, 26 karma follow-ups, 3 random outcomes per option, 70% repeat rule, 7 new card icons. Data rules are unit-tested. Still open: route-only cards ("routes" field, see 1.1) and karma from the change game itself (1.3). Details kept below for reference.

### 1.1 Twelve more base cards (24 in total)
Each card needs a no-cash choice (so a player in debt is never stuck) and every choice must cost something; the unit tests enforce both. Ideas to draw from (all fictional people, PG, satire of the system not of poor people):

| Idea | Situation | Example choices |
|---|---|---|
| Agbero levy at a new stop | A different union collects at a bus stop you do not usually use | Pay / Show your park tag / Drive past |
| VIO-style vehicle check | "Your indicator no dey work" (fictional officer) | Fix on the spot / Settle / Argue |
| Okada blocks the lane | An okada rider cuts in and scratches the bus | Demand money / Let it go / Chase him |
| Pastor preaching on the bus | Preacher wants to collect an offering on your bus | Allow / Ask him to stop / Join in |
| Hawker at the window | Gala and pure water seller wants to ride for free | Let him sell / Charge him / Buy some for passengers |
| Passenger faints from heat | Elderly passenger feels faint | Detour to a clinic / Give water / Keep going |
| Flooded road | Rain from yesterday has flooded the underpass | Drive through / Long way / Turn back |
| Pothole crater | Deep pothole ahead | Slow down / Swerve / Hit it |
| Loud phone call | Passenger shouting on the phone, others complain | Ask him to lower / Turn up the radio / Ignore |
| Exam day students | Big group of students late for an exam | Rush them for half price / Normal fare / Leave them |
| Owner calls | The bus owner wants today's "delivery" money early | Pay now / Promise later / Switch off your phone |
| Tyre puncture | A nail in the tyre | Vulcaniser / Drive on it / Use spare (if Spare tyre owned) |

Route flavour: cards can carry an optional `"routes": ["obalende"]` list so some only appear on certain routes (Obalende: strict officers; Mile 12: market crowds; Ikorodu: long road breakdowns). Not built yet; `Events._eligible` would check it.

### 1.2 Three random results per option ("9 endings per card")
Decided: **random result**, one tap. The player picks an option; the game rolls one of its 3 results.

New data shape for a choice (replaces `effects` / `result` on the choice):
```json
{
  "label": "Settle him ₦500",
  "cost": 500,
  "outcomes": [
    { "weight": 6, "effects": { "goodwill": -2 }, "result": "He waves you on.", "set_flags": ["bribed_officer"] },
    { "weight": 3, "effects": { "goodwill": -2, "cash": -300 }, "result": "\"Na ₦500? My oga go vex.\" He takes more." },
    { "weight": 1, "effects": { "park": -8 }, "result": "His boss sees it. Now the park knows.", "set_flags": ["caught_bribing"] }
  ]
}
```
- `cost` is cash paid up front, the only thing checked for "Not enough cash".
- `Events.choose` rolls an outcome with `Rng.pick_weighted`, applies `cost` + the outcome's effects, sets its flags.
- The result screen shows the rolled outcome's `result` and effects (already how the screen works).
- Tests to update: "every choice costs something" becomes "cost > 0 or every outcome has a negative effect"; "a no-cash choice" checks `cost == 0`.
- Bribery rule stays: no bribe outcome is free of cost, ever.

### 1.3 Karma: every decision can come back
Decided: take the bag/officer follow-ups "up a notch". **Every option sets a flag**, and each flag has at least one follow-up card that helps or hurts later in the run.

- Flags are named for what you did, e.g. `helped_elder`, `cheated_student`, `bribed_officer`, `kept_bag`, `refused_tout`, `charged_rain_price`.
- Follow-up cards use `requires_flags` (already built), come once a run, and have higher weight so they show up.
- Good deeds pay back (the elder's son is a mechanic: free repair; the student's class rides with you: full bus); bad deeds bite (the student posts about you: Goodwill drop; the tout brings friends).
- Possibly also flags from the change game itself (e.g. `refused_discounts_3` after refusing 3 students) so passengers' treatment echoes too.
- Plan: roughly 1 follow-up per base card at first (24), more if time allows.

### 1.4 Repeat rule
Decided: **a card cannot show again until at least 70% of the other eligible cards have shown since it last did.**
- Number goes in `data/game.json` (`"card_repeat_after": 0.7`).
- `Events` keeps a "seen since" list per run instead of the current "not twice in a day" check.
- Unit test: over a long seeded run, no card repeats before 70% of the pool has been seen.

---

## 2. Passengers as people (not squares)
Now: a coloured rectangle per type. Plan: flat cartoon people drawn in code (no downloads), in `IconArt` style, about 260 px tall:
- **Regular**: shirt and trousers, bag on shoulder.
- **Student**: school uniform, backpack, books.
- **Elder**: cap (fila) or headwrap, walking stick, slower walk-in.
- **Big-note payer**: agbada, phone in hand.
- **Fake-note payer**: dark shades, cap low, fidgets.
- Walk in from the side, small bob while waiting, hop into the bus when served, turn and walk off when patience runs out (the tweens for scale/slide already exist in `route.gd`).
- Mouth or bubble "talk" bounce while their voice clip plays.

### 2.1 More passenger types (ideas, need data + art + COPY lines)
Currently 5 types: Regular, Student, Elder, Big-note payer, Fake-note payer.
| Idea | Twist |
|---|---|
| Market woman | Big load: asks to pay for the load too, or refuses |
| Mother with baby | Long patience, big Goodwill swing, sometimes asks for front seat |
| Corper | Pays exact change, gives a Goodwill bonus if served fast |
| Uniformed man | Tries to ride free ("I'm on duty"); Refuse costs Park, Grant costs cash |
| Phone guy | Pays by "transfer" and you must trust it (risk like the fake note) |

---

## 3. Voice lines to record
Decided: **real recorded lines**. Drop each file at the path below (Ogg Vorbis, mono, short, quiet room). The game plays it automatically when that passenger arrives (`AudioBus`, `line_index` in each passenger). No code change needed.

Problem: lines contain `{stop}` (the stop name changes). Options: record the line without the stop ("Abeg!"), or record one clip per stop (too many). Suggested: record the part without the stop name.

| File | Who | Line on screen |
|---|---|---|
| `assets/voices/regular_0.ogg` | Regular | {stop}, abeg! |
| `assets/voices/regular_1.ogg` | Regular | {stop} dey your side? |
| `assets/voices/regular_2.ogg` | Regular | Drop me for {stop}. |
| `assets/voices/student_0.ogg` | Student | {stop}. Abeg, student price! |
| `assets/voices/student_1.ogg` | Student | Conductor, I be student o. {stop}. |
| `assets/voices/elder_0.ogg` | Elder | My son, {stop}. Gently. |
| `assets/voices/elder_1.ogg` | Elder | {stop}, my daughter. Take your time. |
| `assets/voices/big_note_0.ogg` | Big-note payer | {stop}. Na only this big note I get. |
| `assets/voices/big_note_1.ogg` | Big-note payer | Oga, {stop}. Find my change. |
| `assets/voices/fake_note_0.ogg` | Fake-note payer | {stop}! Quick quick, I dey rush. |
| `assets/voices/fake_note_1.ogg` | Fake-note payer | Collect am, {stop}. No wahala. |

Add a row to `CREDITS.md` (Audio) naming who recorded them. Conductor shouts ("Oshodi! Oshodi! Enter with your change!") on the travel screen would be a great extra clip.

---

## 4. Make the meters matter (later, "one good day")
Feedback: the three meters look like background; when they change nobody notices, and players do not know why they matter.
- Bigger meter rows with the icon in front, maybe moved just under the cash.
- First time each meter drops, a one-line tip: "Goodwill 0 = nobody enters your bus."
- Big change (5+): the bar grows, flashes and the number pops in the middle of the screen, not just in the top bar.
- Danger (20 or less): screen-edge red pulse plus the danger sound (sound and bar blink already exist).

### 4.1 Meter levels change how the whole game plays (not only cards) (BUILT 2 Dec, first version)
Built: 7 levels in `data/meter_effects.json`, `GameState.meter_mod`, effects on riders, stop-1 loading, patience, fake notes, trip time, wear, breakdown and tout cards; shown on the travel screen, in the Route sheet when crossed, and on the event card. Not built yet: outcome weights by Goodwill, shop prices by Park, cash/debt cards, `"needs"` on cards, the sputtering engine sound. Section 4 (bigger HUD meters) waits for Karris's pause button in the HUD.
Decided (2 Dec): where each meter sits should change **everything that happens**, not just which cards show. A meter is then a state you feel, not a number you watch. Today the meters only end the run at 0 (or Park at 100).

What each level could change (numbers are placeholders, all in data):

| Meter | High (e.g. 70+) | Low (e.g. 30 or less) |
|---|---|---|
| **Goodwill** | More riders at each stop; passengers wait longer (more patience); students ask for discounts less; kind-choice outcomes roll better; the odd tip | Fewer riders; less patience, more walk-offs; more disputes and fake-note payers; harsh-choice outcomes roll worse |
| **Bus condition** | Faster trips (shorter travel screen); breakdown and flat-tyre cards rarer; passengers a bit more patient (comfortable ride) | Slower trips; breakdown cards much more likely; wear per stop higher; passengers complain (less patience); a sputtering engine sound on the travel screen |
| **Park standing** | Loaded first at the park (more riders at stop 1); tout and levy cards rarer and cheaper; Chairman favour cards more likely | Slow loading (fewer riders at stop 1); park dues cost more; tout, levy and blacklist cards more likely. Near 100: warnings that the union is about to take your bus |
| **Cash** | Shop items feel in reach; "big spender" cards (owner wants more, touts smell money) | In debt: owner and loan cards; cheaper desperate options appear; Morning shows the debt warning (already built) |

How to build it, data first, like the upgrades:
- `data/meter_effects.json`: a list of rules such as `{ "meter": "bus", "below": 30, "mod": "travel_pct", "value": 40 }` or `{ "meter": "goodwill", "above": 70, "mod": "extra_riders", "value": 1 }`.
- `GameState.meter_mod(key)` sums the rules that apply right now (same idea as `GameState.upgrade_mod(key)`), and each system adds it where that thing is decided:
  - `Passengers`: riders per stop, patience, discount and fake-note chances.
  - `DayLoop`: travel time, wear per stop.
  - `Events`: card weights by tag (`breakdown`, `tout`, `officer`, ...) and outcome weights (good outcomes more likely with high Goodwill, for example).
  - `Shop`: prices (Park standing could give a discount).
- Cards and outcomes could also carry `"needs": { "park": [60, 100] }` so some only show at certain levels.
- Show it to the player, or nobody will notice: a small line under a meter when a level kicks in ("Bus 25: slower trips, more breakdowns"), the travel screen visibly slower, a different engine sound. Ties into the bigger meters in section 4.
- Balance sim (Day 5) must include it: these rules can easily snowball (low Goodwill → fewer riders → less cash → worse choices). Keep each effect small and test that a bad day can be recovered.

## 5. UI overhaul and polish day
Agreed to do together later, not now.
- Passengers as people (section 2) and a street background behind them (Lagos skyline, bus stop sign with the stop name).
- Real font (DESIGN.md open item), app icon.
- Morning: weather chip (rain, rush hour, fuel scarcity) and fares that rise with it (PRD section 6).
- Evening: count-up animation for profit; small bus driving home.
- Event card art beyond the placeholder icons.
- Check every screen at 16:9 and 20:9 on the phone; the desktop recorder crops tall screens, so trust the phone.

---

## 6. Still on the original plan (TASKS.md days 4 to 7)
- ~~**Save and load**~~ (DONE 2 Dec): resumes at the exact stop, card or evening; Continue / New run on the main menu; damaged saves fall back safely (unit-tested). Still to check on the phone: kill the app mid-stop and mid-card, then Continue.
- **Pause menu and Android Back** (screen 10): Resume, Settings, Quit run with "Quit run?" confirm. Right now Back may close the app.
- **Run end screen** (screen 7): replace the placeholder overlay; reasons, score, new best, Play again.
- **Settings** (screen 8): sound on/off (`AudioBus.muted` already exists), music on/off, high-contrast.
- ~~**Unlocks and reputation**~~ (DONE 2 Dec as the "Your crew" screen: buses and drivers unlock with reputation). Could also lock routes later.
- ~~**Gameplay overhaul**~~ (DONE 2 Dec): fare call each stop, seats and squeezing, exact payers, fuel tank, owner's delivery with 3 strikes. Needs the balance sim and a phone test.
- ~~**Tutorial**~~ (DONE 2 Dec): first-time tips during play + How to play guide on the main menu.
- **Daily route with share text** (Should): seeded run, same for everyone on a date (`Rng.daily_seed` exists).
- **Balance simulator** (Day 5): `tools/balance_sim.gd`, 1,000 runs per bot. Every price and card number is a placeholder until then.
- **Before the final APK**: remove the `MCPGameBridge` autoload; release keystore via `GODOT_ANDROID_KEYSTORE_RELEASE_*`; README, demo video, licence file.

## 7. Known issues and notes
- Screenshots on the test phone show "not allowed": that is a phone setting, not the game. Use another phone's camera for bug photos.
- The test phone (Redmi, Android 12 Go) is 32-bit and low on storage: it needs about 800 MB free to install. The 32-bit APK is 29 MB; the 64-bit one (for judges) is 27 MB. The engine is ~25 MB of each; only a custom-built engine template would make it smaller.
- USB debugging on that phone drops after 3 seconds (cable/port). Wireless debugging would let Claude install and read errors directly.
- Desktop screenshots of tall (20:9) screens are cropped by the recorder; layout checks at 20:9 were done by measuring, not by eye.
- Quitting the desktop game while music plays logs "resources still in use"; harmless. Headless runs (tests) are silent on purpose.
