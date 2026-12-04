# Danfo Empire: Next

Everything we have agreed to do but not built yet, with enough detail to pick any item up cold.
Written 2 Dec 2026 (build Day 3). Tick items off here as they land, and move decisions to `docs/DECISIONS.md`.

Order of work agreed so far: **feel first (done) → event cards (done) → passengers as people → the rest.**
Priority list for cutting is still PRD section 12: Must, then Should, then Stretch.

---

## 0. Phone playtest bugs (found 2 Dec night, BUILT 3 Dec; phone check still to do)

Status 3 Dec: 0.1 to 0.5 are built, unit-tested and screenshotted on the desktop (with `--safe=120,60`). Still open: the 0.2 question below, and the phone check of scrolling (0.5) and the top bar (0.3) on a new APK.

Hero played the new UI build (`build/danfo-empire-64bit.apk`) on the phone and found five problems. Each one below has what happens, why it happens (from reading the code), and the fix. None of these change the game's numbers, so the balance stays the same.

### 0.1 Running out of fuel: the tank stays at 0 for the rest of the route (DONE 3 Dec)
**What happens.** The tank runs dry mid-route. The game says "Tank empty! Roadside fuel ▼ −₦X" and carries on, but the fuel number stays at 0 at every stop after that. It looks like the bus is driving on nothing, or like the game is broken.

**Why.** `DayLoop._burn_fuel()` (`src/systems/day_loop.gd`) runs at the start of every leg. When the tank holds less than one leg needs, it charges roadside prices for only the missing part of *that one leg* and sets `GameState.fuel = 0`. On the next leg the tank is still 0, so it charges again, and so on. The player pays for every leg but never sees fuel in the tank.

**Fix.**
- When the tank cannot cover the next leg, the roadside seller fills it with enough for **every leg left today** (the legs to the remaining stops), at the roadside price (`roadside_mult`, 2×). Then the next leg burns as normal.
- The tank then counts down stop by stop and reaches 0 at the last stop, which is what the player expects to see.
- **The total cost is exactly the same as now.** Today you pay "missing part of this leg" plus a full leg's price for each later leg. The new way charges the same amount once, up front. No balance change.
- The message becomes "Out of fuel! Roadside fuel for the rest of the trip ▼ −₦X" (added to `docs/COPY.md`). The "roadside" first-time tip stays.
- Unit test (`check_management` in `tests/run_tests.gd`): with an empty tank, after the first leg the tank holds `need × (legs left − 1)`, the cost is `missing × price × roadside_mult`, and the tank is 0 after the last stop.

### 0.2 "Give ₦150" and the event card titles are hard to read (DONE 3 Dec, question open)
**What happens.** The big "Give ₦150" amount on the change screen and the titles on event cards use the Danfo font. It is a decorative sign-writer face: fine for a logo, but hard to read quickly on a small screen, and you need to read the change amount at a glance.

**Why.** In the UI overhaul both were given `Ui.display_font()` (Danfo). Lines: `src/scenes/route.gd` (`_due` label, and the fare-call title) and `src/scenes/event_card.gd` (card title).

**Fix.**
- "Give ₦X", the fare-call title and event card titles switch to **Baloo 2 ExtraBold** (`Ui.font(800)`), the same family as the rest of the text, at the same large size. Still big and bold, but plain letter shapes.
- Danfo stays only where it is decoration, not information you act on: the "Danfo Empire" logo on the main menu and the bus slogan.
- **Question for Hero (morning):** should the other big numbers and titles also move off Danfo? These are the cash in the top bar, the evening profit "+₦1,550", and the screen titles "DAY 2" and "SHOP". Recommendation: yes for cash and profit (numbers must be readable), keep Danfo for screen titles. **Answered 3 Dec: cash and profit moved to Baloo 2 ExtraBold; screen titles keep Danfo.**

### 0.3 The meters at the top do not show on the phone (DONE 3 Dec, phone check to do)
**What happens.** On the phone the Goodwill, Bus and Park meters in the top bar are missing or hidden. On the desktop they show.

**Why (confirmed in the code).** Two things add up:
- **Main cause.** The top bar grows by the phone's notch height: `hud.gd` adds `Ui.safe(self).x` to its padding. Every screen below it is pushed down by the same amount: `Ui.below_hud(c)` sets `offset_top = HUD_H + Ui.safe(c).x`. But `Ui.safe(node)` reads `node.get_viewport_rect()`, and on the route screen `below_hud` is called **before** the node is added to the scene. The calls are `route.gd` `_layout`, `_travel` and `_call` (`Ui.below_hud(...)` comes before `add_child(...)`). A node outside the scene has no viewport, so the notch height comes back as 0. Result: the top bar is, say, 100 px taller on the phone, but the route screen starts 100 px too high. The street picture is opaque, so it covers the bottom of the top bar, which is exactly where the meters are. Godot also logs an error each time. The desktop never shows this because it has no notch (`Ui.safe` returns 0 there).
- **Small extra.** Even with no notch, the top bar is 241 px tall (measured) but screens start at `HUD_H` = 236 px, so 5 px overlap.

**Fix.**
1. `Ui.safe` reads the notch from the game's root window (`(Engine.get_main_loop() as SceneTree).root.get_visible_rect()`) instead of from the node. Then it gives the right answer even before a node is added, and every caller is fixed in one place.
2. Shrink the top bar's spacing so its contents fit inside `HUD_H` (236 px), and turn on `clip_contents`, so the 5 px overlap cannot happen.
3. Add a desktop test switch, `-- --safe=TOP,BOTTOM` (for example `--safe=120,60`), that makes `Ui.safe` pretend there is a notch and a gesture bar. Then the phone layout can be screenshotted on the PC before building an APK. Check the route, morning, evening, shop and card screens with it.
4. Phone check after the new APK. If the meters still hide, a phone screenshot is needed.
5. **Phone check 3 Dec: meters still cut off.** Root fix: the Route scene now stacks the top bar and a body box (route, travel, fare call, Morning, Evening, Shop, card) in one column, so every screen starts exactly where the bar really ends and nothing can cover it, whatever the notch reports. `Ui.below_hud` now just fills the body. The bar is no longer clipped: its content is 254 px, so the old 236 px clip was cutting the bottom of the meter bars. Phone check again on the next APK.

### 0.4 Fuel is a small line of text in the passenger box; make it a real gauge (DONE 3 Dec)
**What happens.** Fuel shows as "Fuel 42" in the small info box beside each passenger, together with seats and the waiting count. It repeats for every passenger, is easy to miss, and does not look like something that matters, even though running dry costs double.

**Fix.**
- Fuel moves to the **top bar** as a proper gauge between the day chip and the cash: a fuel-can icon, a short bar (0 to 100, the tank size), and the number.
- The gauge turns red and pulses when the tank holds less than one leg of today's route (same style as the other meters in danger), so the player sees trouble coming before the "Out of fuel" message.
- It updates when fuel is bought in the morning, at every stop (fuel burns on the drive), and when roadside fuel is bought. The bar reads `GameState` and listens to `cash_changed`, `stop_started` and `fuel_ran_out`; it never writes state.
- The passenger info box keeps only the passenger type, the waiting count and the seats. "Fuel N" is removed from it.

### 0.5 Cannot scroll on the phone (DONE 3 Dec, phone check to do)
**What happens.** Lists that are longer than the screen do not scroll with a finger: the shop, the crew picks and the How to play guide. The morning screen (fuel slider and 3 route buttons) can also run off the bottom of shorter phones, and it has no scroll at all.

**Why.** Checked in the Godot source (`scene/gui/scroll_container.cpp`). A `ScrollContainer` only scrolls with a finger if the touch reaches the container itself. Our lists are full of buttons and panels, and a Button stops the touch by default (`MOUSE_FILTER_STOP`), so the container never sees the finger move. On desktop the mouse wheel works, which is why it was not caught. Also, the scroll "dead zone" defaults to 0, so as soon as touches do get through, the smallest wobble would count as a scroll.

**Fix.**
- New helper `Ui.touch_scroll(scroll)`, used on every scrolling list (shop, crew, guide, and the morning screen, which gets a scroll container too):
  - sets every Button and panel inside the list to `MOUSE_FILTER_PASS`, so the touch reaches the container and the button still works. This includes items added later, when the shop or crew list refreshes.
  - sets a dead zone of about 40 px (base 1080 width), so a tap is still a tap and only a real drag scrolls.
- Godot already cancels a button press when a scroll starts (`NOTIFICATION_SCROLL_BEGIN` in `base_button.cpp`), so dragging over the "Buy" button will **not** buy anything.
- Unit test: after `Ui.touch_scroll`, buttons inside the list (including one added afterwards) pass touches through.
- This needs a phone test: finger scrolling cannot be tested on desktop, because Godot ignores emulated touch for scrolling.

### 0.6 "Restart the tutorial": already there
Main menu → **How to play** → **Show first-time tips again** (at the bottom of the guide). It resets every first-time tip, so the tips show again in the next run. The Settings and Pause screens can call the same function, `SaveStore.reset_tips()`. Nothing to build.

### Order of work (3 Dec)
1. Fuel refill (0.1) and the fuel gauge (0.4): one change to `day_loop.gd`, `hud.gd` and `route.gd`, plus the test.
2. Readable font (0.2).
3. Top bar fit and the `--safe` test switch (0.3), then screenshots with a fake notch.
4. Touch scrolling (0.5).
5. `bash scripts/smoke.sh`, desktop screenshots, new APKs, and a phone check of scrolling and the top bar.

---

## 0.7 Ways to raise the Bus meter (agreed 3 Dec, BUILT 3 Dec)
Built as below, with two changes: neither the morning repair nor the full service is a ledger line (they are bought before the route, like the shop, and the ledger covers the drive), and the full service is once a day, not once per visit (closing and reopening the shop would allow unlimited buys). Cards: the pothole gets "Welder checks the axle ₦600"; the vulcaniser (flat tyre) and the mechanic (small breakdown) now raise Bus +3 / +6 / 0. Unit test: `check_repairs`. Still to do: the balance sim.
Today Bus only goes up through a few event-card outcomes (mostly follow-ups), so a worn bus just slides to 0. Hero picked three fixes. All numbers are placeholders for the balance sim; prices and amounts go in `data/`, new lines in `docs/COPY.md`.
1. **Mechanic in the Morning.** A secondary "Repair ₦800 · Bus +10" button on the Morning screen, once a day (greyed out when used or unaffordable). Logic in `day_loop.gd` (e.g. `repair()`), numbers in `game.json` (`"repair": {"price": 800, "bus": 10, "per_day": 1}`), ledger line `repair`.
2. **Full service in the Shop.** A one-time-per-visit item "Full service ₦2,000 · Bus +25" in the shop list (not an upgrade level). Logic in `shop.gd` (e.g. `service() -> bool`, `can_service()`), numbers in `upgrades.json` or `game.json`.
3. **More repair outcomes on existing cards.** Give the pothole, flat tyre and breakdown-style cards a paid choice whose outcomes raise Bus (e.g. +3 / +6 / 0), keeping the rules: every choice costs something, one no-cash choice per card.
Check: the balance sim must show repairs keep a careful player alive without making Bus free to ignore.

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

## 3. Voice lines (DROPPED 3 Dec)
Hero decided not to record passenger voices. The voice playback code was removed from `AudioBus`.

---

## 4. Make the meters matter (later, "one good day")
Feedback: the three meters look like background; when they change nobody notices, and players do not know why they matter.
- Bigger meter rows with the icon in front, maybe moved just under the cash.
- First time each meter drops, a one-line tip: "Goodwill 0 = nobody enters your bus."
- Big change (5+): the bar grows, flashes and the number pops in the middle of the screen, not just in the top bar.
- Danger (20 or less): screen-edge red pulse plus the danger sound (sound and bar blink already exist).

### 4.1 Meter levels change how the whole game plays (not only cards) (BUILT 2 Dec, first version)
Built: 7 levels in `data/meter_effects.json`, `GameState.meter_mod`, effects on riders, stop-1 loading, patience, fake notes, trip time, wear, breakdown and tout cards; shown on the travel screen, in the Route sheet when crossed, and on the event card. Not built yet: outcome weights by Goodwill, shop prices by Park, cash/debt cards, `"needs"` on cards, the sputtering engine sound. Section 4 (bigger HUD meters) is still to do.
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
Later, not now.
- Passengers as people (section 2) and a street background behind them (Lagos skyline, bus stop sign with the stop name).
- Real font (DESIGN.md open item), app icon.
- Morning: weather chip (rain, rush hour, fuel scarcity) and fares that rise with it (PRD section 6).
- Evening: count-up animation for profit; small bus driving home.
- Event card art beyond the placeholder icons.
- Check every screen at 16:9 and 20:9 on the phone; the desktop recorder crops tall screens, so trust the phone.

---

## 6. Still on the original plan (TASKS.md days 4 to 7)
- ~~**Save and load**~~ (DONE 2 Dec): resumes at the exact stop, card or evening; Continue / New run on the main menu; damaged saves fall back safely (unit-tested). Still to check on the phone: kill the app mid-stop and mid-card, then Continue.
- ~~**Pause menu and Android Back**~~ (DONE 4 Dec): pause button in the top bar; Resume, Sound on/off, How to play, Main menu (run stays saved, so no "Quit run?"). Android Back / Esc: pause or resume in a run, leave from the crew and run end screens, quit from the main menu. New run over a saved run asks "Start over?".
- ~~**Run end screen**~~ (DONE 4 Dec): reason icon and line, "Run over" / "Week complete!", New best badge, score card (days, cash, reputation), Play again and Main menu.
- ~~**Settings**~~ (DONE 4 Dec): Settings screen from the main menu and the Pause menu: Sound on/off and High contrast on/off (a full-screen contrast filter, `Contrast` autoload, strength `high_contrast` in game.json). Both saved.
- ~~**Unlocks and reputation**~~ (DONE 2 Dec as the "Your crew" screen: buses and drivers unlock with reputation). Could also lock routes later.
- ~~**Gameplay overhaul**~~ (DONE 2 Dec): fare call each stop, seats and squeezing, exact payers, fuel tank, owner's delivery with 3 strikes. Needs the balance sim and a phone test.
- ~~**Tutorial**~~ (DONE 2 Dec): first-time tips during play + How to play guide on the main menu.
- ~~**Daily route with share text**~~ (DONE 4 Dec): main menu button; same seed for everyone on a date, Classic Danfo and Sola; replays allowed, the day's best is kept; Share result copies a text to paste anywhere (no share sheet without an Android plugin).
- **Balance simulator** (Day 5): `tools/balance_sim.gd`, 1,000 runs per bot. Every price and card number is a placeholder until then.
- ~~**Edge-case simulator**~~ (BUILT 4 Dec: `tools/edge_cases.tscn`, 1,167 cases in ~20 s, part of `smoke.sh`. Found and fixed: a damaged save could hold more fuel than the tank, and a damaged save at the Morning could offer no routes (soft-lock). Not covered headless: sound (audio is off without a display), Back on the crew and run end screens (it changes scene; checked by what it would do). Original brief: run 500+ edge cases headless through the real systems and screens, then fix everything that comes up. Cover at least: every ending on every day (incl. two at once), Cash at and just past the debt limit, every meter at 0, 1, 20, 21, 99, 100; empty tank on every leg and the last leg; every card and every outcome (incl. "music" blow/stop, route-only and max_fuel cards, karma follow-ups); every upgrade level and paint with 0 cash; crew picks incl. locked ones; weather x route x fare call x squeeze; Pause, Settings and Back from every screen (incl. during a card song, the run end delay and the fuel stop); Continue from a save at every phase, plus damaged saves; daily route replays and the best result; a full 7-day win and a Day 1 loss. Each case: no SCRIPT ERROR, no soft-lock, the ledger adds up, no sound left playing after leaving the run. Log the failures to `docs/NEXT.md` and fix them.
- **Before the final APK**: remove the `MCPGameBridge` autoload; release keystore via `GODOT_ANDROID_KEYSTORE_RELEASE_*`; README, demo video, licence file.

## 7. Known issues and notes
- Running dry mid-route (3 Dec): the bus now rolls to a stop on the travel screen (shake, red flash, alarm, buzz) and a big "OUT OF FUEL!" card shows the roadside cost with one "Pay and go" button; the trip waits for it. The "roadside" first-time tip is gone (the card says it).
- "System UI isn't responding" on the Redmi (3 Dec), when the phone is already busy (MTN app, long use). The game starved Android's own UI. Lightened: `run/low_processor_mode` (no redraw when nothing moves), `run/max_fps.arm32=30` (the 32-bit APK runs at 30 FPS; 64-bit stays 60), and `Ui.font()` shares one font per weight instead of a new one per label. Phone check on the next APK; if it still happens, next suspects are the three looping Ogg streams (music, traffic, crowd).
- Screenshots on the test phone show "not allowed": that is a phone setting, not the game. Use another phone's camera for bug photos.
- The test phone (Redmi, Android 12 Go) is 32-bit and low on storage: it needs about 800 MB free to install. The 32-bit APK is 29 MB; the 64-bit one (for judges) is 27 MB. The engine is ~25 MB of each; only a custom-built engine template would make it smaller.
- USB debugging on that phone drops after 3 seconds (cable/port). Wireless debugging would let Claude install and read errors directly.
- Desktop screenshots of tall (20:9) screens are cropped by the recorder; layout checks at 20:9 were done by measuring, not by eye.
- Quitting the desktop game while music plays logs "resources still in use"; harmless. Headless runs (tests) are silent on purpose.
