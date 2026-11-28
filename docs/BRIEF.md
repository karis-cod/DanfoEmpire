# Danfo Empire: master brief for Claude Code

> Hand this file to Claude Code at the start of the first session. It is the full context of a long planning chat between the owner and Claude (claude.ai). Read it completely, then follow section 12 ("Your first session").
> Save it in the repo as `docs/BRIEF.md`.

---

## 0. How to treat this document

- Everything marked **[DECIDED]** was chosen by the owner. Do not change it without asking.
- Everything marked **[ASSUMPTION]** was inferred. Confirm with the owner before depending on it.
- Everything marked **[OPEN]** is an unanswered question. Ask the owner in your first session (section 12).
- Facts about the hackathon come from the owner pasting the official page. Re-check the page (https://mavuly.com/hackathon) if you can reach it. The planning chat could not open it.
- Do not invent facts about the hackathon, judges, or prizes.

---

## 1. The goal

Win (or place in the top 3 of) the **Mavuly Hackathon 2026**, a mobile game and app hackathon for Nigerian developers. The owner and one friend (team of up to 3 allowed) will build a mobile game called **Danfo Empire**.

### 1.1 Official hackathon facts (pasted by the owner from the Mavuly page)

| Item | Detail |
|---|---|
| Who | Game developers and mobile app developers |
| Entry routes | Enter a mobile game you already have, OR build a mobile game/app during the hackathon |
| Team size | Solo, or up to 3. One person submits the entry |
| Register by | 27 November 2026 (closes 11:59 PM local time) |
| Onboarding session | Sent to registered participants |
| Hackathon starts | 30 November 2026 |
| Submissions close | 6 December 2026, 11:59 PM WAT |
| Prize pool | ₦500,000: 1st ₦250,000, 2nd ₦150,000, 3rd ₦100,000 |

**Judging criteria (verbatim intent):**
1. Would people actually play the game or use the app?
2. Can someone understand it quickly?
3. Does it run without breaking?
4. For a game: is there a reason to play it more than once?
5. (For an app: does it solve a clear problem for a clear set of people. Not applicable to us.)

**Rules:**
1. Register on the page by 27 November 2026.
2. Solo or team of up to 3. One person submits.
3. Enter with an existing mobile game, or build a mobile game or app from 30 Nov to 6 Dec.
4. The entry needs: **project name, description, a public GitHub repository, and a demo video** (MP4, WebM or MOV, up to 300 MB).
5. Submit by 11:59 PM WAT on 6 December 2026.
6. **The project must be the team's own work.**
7. Submitting does not guarantee a prize.

### 1.2 What the criteria imply

The criteria reward **clarity, stability, and replayability**. They do not mention originality, scale, or technical depth. So:
- A small, polished, stable game beats an ambitious, buggy one.
- The first 30 seconds must be understandable with no tutorial wall.
- "Runs without breaking" means it must be tested on a real low-to-mid-range Android phone.
- "Reason to play more than once" means run variety, unlocks, and a daily challenge.

---

## 2. IMPORTANT: rules about building and AI use

- **[DECIDED]** Gameplay code is only written during the build window: **30 Nov to 6 Dec 2026**. Before that date, do planning, documentation, and project scaffolding only (see section 12). Do not write gameplay code before 30 Nov unless the owner confirms the organizers allow it.
- **[OPEN]** The rules say the project "must be your own work" and say nothing about AI tools. The owner has not yet confirmed with the organizers whether AI-assisted coding is allowed. Ask the owner whether they have asked (the site has a Contact page). If the answer is "AI is restricted", change your role to explainer/reviewer/debugger and do not write large parts of the code.
- **[DECIDED]** Commit steadily from the first build day with meaningful messages. A single huge commit at the end looks suspicious to judges.
- Keep a `CREDITS.md` listing every external asset, library, and tool, with its licence. Do not use assets with unclear licences.

---

## 3. Competitive landscape (research findings)

Danfo games already exist, and Nigerian judges may know them:
- **Lagos Run**: free browser game, went viral in late Sept 2026; drive a yellow danfo, pick up passengers, dodge traffic, leaderboard, real Lagos radio streams.
- **ChopUp's Danfo series** (2D, claimed 700k+ players) and **Danfo Reloaded II** (Lagos route map, garage upgrades, social features).
- **Gamsole's Gidi Run** (endless runner with traffic cops and conductors).
- **Danfo Hustle: Lasgidi Payback**: story-driven action-driving game in development for mobile.
- **How to Be a Conductor in Lagos**: a conductor game in development by a Nigerian indie developer.
- **BetKing's Danfo Lagos** (casino-style).

A published review of Lagos Run noted that Lagos traffic chaos is negotiated through **people**: conductors, touts, and officials. Existing games mostly focus on driving or on simple conductor tasks.

**Our differentiation [DECIDED]:** do not make a driving game. Make a **people-and-consequences management game**: a run is a business week where you balance cash, passenger goodwill, bus condition, and your standing with the park (touts/union). Signature feature (if time allows): decoding the conductor's garbled stop shouts.

---

## 4. Game design: Danfo Empire

### 4.1 One-line pitch

> Run a Lagos danfo for one day without going broke, losing your passengers, or losing your bus.

### 4.2 Structure

- A **Run** is a "Week" of up to 7 **Days** (a run can end early on failure).
- A **Day** lasts about 3 real minutes with three phases:
  1. **Morning (~20 s):** shop (upgrades), choose today's route, see today's conditions (weather, rush, fuel).
  2. **Route (~120 s):** 4 to 6 stops. Serve passengers, handle event cards between stops.
  3. **Evening (~20 s):** ledger screen: earnings versus costs and dues, meter changes, unlocks.
- Between runs: meta progression screen (unlocks, daily route, best scores).

### 4.3 The four meters (Reigns-style pressure system)

Each is 0 to 100 except Cash:

| Meter | Meaning | Ends the run when |
|---|---|---|
| **Cash** (₦) | Money in hand | Debt exceeds the debt limit at end of a day |
| **Goodwill** | Passengers' trust and word of mouth | Reaches 0 ("Nobody enters your bus") |
| **Bus condition** | Health of the bus | Reaches 0 ("Bus breaks down for good") |
| **Park standing** | Relationship with touts/union at the park | Reaches 0 (locked out of the park) or 100 (union takes over your bus: "you work for them now") |

Inspiration: in real life, drivers report spending thousands of naira per day on informal levies, so the economy should feel squeezed, with real trade-offs and no free option.

### 4.4 Route phase mechanics

**Serving passengers (core skill loop):**
- At each stop, 1 to 3 passengers appear. Each shows: destination call, fare owed, note paid, patience bar.
- The player taps a passenger, then taps change denominations (₦50, ₦100, ₦200, ₦500) to build exact change. Exact change auto-completes. Too much change = loss (Cash). Running out of patience = lose Goodwill.
- One-thumb friendly. Large buttons in the lower third of the screen.

**Passenger types (MVP set of five):**
1. **Regular:** straightforward.
2. **Student:** asks for a discount (choice: grant it for +Goodwill, −Cash; or refuse).
3. **Elder:** needs more time and a seat; patience is longer, but Goodwill swings are bigger.
4. **Big-note payer:** pays with a large note; harder change.
5. **Fake-note payer:** the note looks suspicious; player must spot it (visual tell) and tap "Reject" or accept the loss.

**Fares follow the city's mood:** base fares multiply with rain, rush hour, and fuel scarcity. Higher fares also make passengers less patient.

**Event cards between stops (2 to 3 per day):**
- A card shows a situation, art/icon, and 2 or 3 choices. Choices change the meters and can set flags that cause follow-up cards later in the run.
- Tone: satirical but not mean. **Use fictional names** for officials and groups. No real politicians, no real named individuals, no sexual content, no gore, no real hate. Rating target: PG.

**MVP event card list (12):**
1. Rain starts (fares up, patience down)
2. Fuel queue (spend time or pay more)
3. Park dues demanded by a tout (pay / negotiate / refuse)
4. Roadside officer flags you down (pay a fine / argue / take the long way)
5. Small breakdown (repair now or limp on)
6. Overloaded bus request (take extra passengers for cash, risk fine and Bus condition)
7. Passenger dispute over change (take sides)
8. Passenger forgets their bag (return it or keep it)
9. A rival conductor poaches your stop (compete or concede)
10. Blocked road (detour costs time)
11. Free ride request from a friend of the park (Park standing vs Cash)
12. Radio blares a hit song (mood event: +Goodwill if you turn it up)

### 4.5 Signature feature (STRETCH): decoding the conductor's shout

Real conductors shout abbreviated, flipped, run-together stop names. Passengers hear a garbled call (e.g. "Oshodi kan!" or "Eko Straight!") and the player must match each call to the right waiting passenger and route. This is culturally authentic, original, and demos well in a 10-second clip. Build it only after the core loop is stable (see the priority plan in section 9).

### 4.6 Mid-run strategic fork (STRETCH)

Around Day 4, a franchise offer appears (based on the real regulated-franchise reform for danfo operators): join for steady pay but less freedom (higher dues, lower payout variance, fewer free choices), or stay independent. This makes runs differ.

### 4.7 Meta progression (roguelite layer)

- Each run is a "Week". Between runs, spend **Reputation points** (earned at the end of a run) to unlock:
  - **Routes** (Lagos-flavoured, e.g. Yaba, Oshodi, Ojuelegba, Obalende; see section 4.9)
  - **Bus liveries and slogans** (cosmetic; danfo graffiti slogans like "Ese Oluwa", "Mafo")
  - **Conductor perks** (e.g. "Fast hands": more patience; "Smooth talker": cheaper discounts)
- **Daily route [DECIDED]:** a seeded run (same randomness for everyone that day, seed from the date) with a shareable score text (use the OS share sheet).
- All saves local on the device (JSON). No accounts, no backend. The game must work fully offline.

### 4.8 Shop upgrades (MVP set)

| Upgrade | Effect |
|---|---|
| Seat covers | +Goodwill gain |
| Engine tune | Lower breakdown chance |
| Loud horn | Faster stop pickups, small Goodwill loss |
| Spare tyre | Absorbs one Bus condition hit |
| Cash box | Reduces wrong-change losses |

Prices and effects are placeholders. Tune with the balance simulator (section 8).

### 4.9 Routes

Use real Lagos area names for flavour (Yaba, Oshodi, Ojuelegba, Obalende, Ikorodu, Mile 12, Ojota). Each route has a set of stops, a base fare range, and a hazard profile (e.g. Oshodi: high demand, high dues; Ikorodu: long, fuel-sensitive). Keep names generic and respectful.

### 4.10 Tone and content rules

- PG. Satire of the system, not of poor people.
- No real politicians, brands, or named individuals. Officials are fictional ("Officer Bello", "Chairman of the Park").
- Use Nigerian English and Pidgin lightly and authentically in passenger lines. Keep a `docs/COPY.md` of all lines so they are easy to review.
- Money and bribery appear as satire with consequences; never reward corruption without a cost.

---

## 5. UX rules for a mobile game

- Touch targets at least 48dp (about 7 to 10 mm), with padding so interactive elements never touch.
- Primary actions in the thumb zone (lower third, within comfortable thumb reach).
- Respond to every tap in under 100 ms (visual + sound + haptic if available).
- Text contrast at least 4.5:1. Danfo yellow and black help. Offer a high-contrast / colour-blind-friendly option (do not rely on colour alone to carry meaning).
- Minimal onboarding: teach the first change-giving action in play, not in screens of text. The first level is the pitch.
- Clear hierarchy: cash and meters always visible, one primary action at a time.
- Portrait orientation. Respect safe areas / notches.
- Playtest with a friend who has never seen it, saying nothing, and note where they get stuck.
- Run without breaking on a low-end Android device: keep draw calls and particle counts low; target a steady 60 FPS.

---

## 6. Technical plan

### 6.1 Engine [ASSUMPTION, confirm in section 12]

**Godot 4.x with GDScript**, exporting an **Android APK**. Reasons found in research: Godot scene and resource files are plain text so Claude Code can read and write them; the Godot CLI supports headless runs, tests, and exports; Godot is widely used in game jams.

**Fallback [ASSUMPTION]:** if the owner prefers web tech, use Phaser (TypeScript) wrapped with Capacitor for Android, with Playwright for QA. If the owner's team already knows Unity or Flutter/Flame, switch and adapt this brief.

**Prerequisites the owner must install (Claude Code cannot do these for them):** Godot 4 (with Android export templates), Android SDK + command-line tools, a JDK, and `adb` for installing on a phone. Check `godot --version` and `adb devices`.

### 6.2 Architecture (Godot)

- **Autoloads (singletons):** `GameState` (current run: meters, day, flags), `EventBus` (signals; systems never call each other directly), `SaveStore` (load/save JSON), `Rng` (seedable RNG for the daily route), `AudioBus`.
- **Three layers:** data (JSON/Resources), systems (pure logic, no UI), UI (scenes).
- **Data-driven content:** event cards, passenger types, routes, upgrades, and copy live in JSON files under `data/`, validated by a script. Adding a card must never require code changes.
- **Portrait 1080×1920 base**, stretch mode set for mobile scaling. Test on 16:9 and tall (20:9) aspect ratios.
- **Art:** simple flat vector/CSS-like shapes and a limited palette (danfo yellow `#F7C600`, black, warm neutrals). Avoid heavy textures. Placeholder art first, polish later.
- **Audio:** short sound effects (tap, coin, error, horn). Music optional and low priority. Keep file sizes small.
- **No network code, no ads, no analytics.**

### 6.3 Proposed repo layout

```
danfo-empire/
├── CLAUDE.md                  # short, concrete; imports docs (see section 7.1)
├── CLAUDE.local.md            # gitignored, personal
├── README.md                  # for judges (section 10.2)
├── CREDITS.md                 # every asset/library/tool + licence
├── LICENSE                    # [OPEN] ask owner (MIT suggested)
├── .gitignore
├── project.godot
├── export_presets.cfg
├── docs/
│   ├── BRIEF.md               # this file
│   ├── PRD.md                 # product requirements (section 4 distilled)
│   ├── ARCHITECTURE.md
│   ├── DESIGN.md              # art direction, UI, audio, copy tone
│   ├── COPY.md                # all in-game text
│   ├── TASKS.md               # day-by-day checklist
│   └── DECISIONS.md           # log of design/tech decisions
├── data/
│   ├── events.json
│   ├── passengers.json
│   ├── routes.json
│   └── upgrades.json
├── src/
│   ├── autoload/
│   ├── systems/
│   ├── ui/
│   └── scenes/
├── tests/
├── tools/
│   ├── balance_sim.gd         # headless simulation of N runs
│   └── validate_data.gd
├── scripts/
│   ├── smoke.sh               # headless boot + tests; used by the Stop hook
│   └── build_apk.sh
└── .claude/
    ├── rules/
    ├── skills/
    ├── agents/
    └── settings.json          # hooks and permissions
```

---

## 7. Claude Code setup (files to create)

Facts about Claude Code, from the official docs (verify against https://code.claude.com/docs if anything below has changed):
- `CLAUDE.md` is the only file Claude Code loads automatically every session. It is **context, not enforced configuration**, so write instructions concrete enough to verify and keep it short.
- A project `CLAUDE.md` lives at `./CLAUDE.md` or `./.claude/CLAUDE.md`. You can import other files with `@path` syntax. `CLAUDE.local.md` holds personal preferences and should be gitignored.
- `.claude/rules/*.md` hold topic- or path-scoped instructions.
- Skills live at `.claude/skills/<name>/SKILL.md` (YAML frontmatter with name and description, then instructions) and create a `/name` command. Files in `.claude/commands/` still work.
- Custom subagents live in `.claude/agents/*.md`.
- Hooks are configured in `.claude/settings.json`. **Check the current hooks documentation before writing this file.** The format below is a best guess.
- Claude Code reads `CLAUDE.md`, not `AGENTS.md`.
- Best practice from the docs: give Claude a check it can run (tests, build, screenshot), use plan mode for multi-file work, and watch the context window.

### 7.1 `CLAUDE.md` (create this; keep it under about 80 lines)

```markdown
# Danfo Empire

Mobile game (Godot 4, GDScript, Android) for the Mavuly Hackathon 2026.
Pitch: run a Lagos danfo for one day without going broke, losing passengers, or losing your bus.

## Hard rules
- Build window is 30 Nov to 6 Dec 2026. No gameplay code before 30 Nov unless the owner says organizers allow it.
- Submission due 6 Dec 2026, 11:59 PM WAT: public GitHub repo, demo video (MP4/WebM/MOV, <=300 MB), name, description.
- The project must be the team's own work. Confirm the AI-use position with the owner before writing large amounts of code.
- Commit small and often with clear messages. Never leave work uncommitted at the end of a session.
- Log every external asset in CREDITS.md. No assets with unclear licences.
- PG content, fictional names for officials, no real politicians or brands.

## Judging criteria (build to these)
1. Would people actually play it?  2. Understandable quickly?  3. Runs without breaking?  4. Reason to replay?

## Commands
- Run headless smoke test: `scripts/smoke.sh`
- Validate data files: `godot --headless -s tools/validate_data.gd`
- Balance sim: `godot --headless -s tools/balance_sim.gd`
- Android debug APK: `scripts/build_apk.sh`

## Conventions
- Systems never call each other directly; use `EventBus` signals.
- Content lives in `data/*.json`. Adding a card or upgrade must not need code.
- UI: touch targets >= 48dp, primary actions in lower third, portrait only.
- Always finish a task by running the smoke test. If it fails, fix before reporting done.

## Read these
@docs/PRD.md
@docs/ARCHITECTURE.md
@docs/DESIGN.md
@docs/TASKS.md
```

### 7.2 Rules (`.claude/rules/`)

Create these small files (each under about 30 lines, concrete and checkable):
- `ui-mobile.md`: the UX rules in section 5.
- `balance.md`: all numbers live in data files; every change to numbers is followed by running the balance simulator and recording the result in `docs/DECISIONS.md`; target win rate and run length (see section 8).
- `content-tone.md`: section 4.10.
- `gdscript-style.md`: typed GDScript, signals over direct calls, one responsibility per script, no magic numbers.

### 7.3 Skills (`.claude/skills/<name>/SKILL.md`)

Write each with a clear `description` so Claude knows when to load it.
- **`playtest`**: boots the game headless (or runs on a connected phone via adb), plays a scripted scenario, captures screenshots, lists UI problems against section 5.
- **`balance-sim`**: runs the simulator with several bot policies (greedy, cautious, random), prints survival rate, average day reached, and meter distributions; flags dominant strategies.
- **`build-apk`**: runs the export, confirms the APK exists, reports its size, and gives the `adb install` command.
- **`ship-check`**: scores the current build against the four judging criteria, checks the submission checklist (section 10), and reports what is missing.
- **`cut-scope`**: given time left and the priority list in section 9, recommends what to cut.

### 7.4 Subagents (`.claude/agents/*.md`)

- **`game-designer`**: owns balance, cards, and pacing; read-only plus edits to `data/` and `docs/`.
- **`ui-reviewer`**: reviews screens against section 5; read-only.
- **`qa-breaker`**: its only job is to find ways to crash or soft-lock the game (rapid taps, rotation, pausing mid-event, empty save file, corrupted save); reports reproduction steps.
- **`pitch-writer`**: drafts the README, demo script, and submission description in section 10.

### 7.5 Hooks (`.claude/settings.json`)

- A **Stop hook** that runs `scripts/smoke.sh` so a turn cannot end while the smoke test fails. (Per the docs, Claude Code overrides the hook after 8 consecutive blocks.) Keep the smoke test fast.
- Optionally a PostToolUse hook that runs a GDScript format/lint check on edited `.gd` files.

### 7.6 Third-party resources found in research (optional; vet before installing)

Skills, plugins, and hooks run with your permissions. **Read every file before installing and do not install anything the owner has not approved.** The brief does not depend on any of these.
- Claude-Code-Game-Studios (github.com/Donchitos/Claude-Code-Game-Studios): large template of game-studio agents and skills. Too heavy to use whole; copy ideas or a few files only.
- Godogen (github.com/matthias-scale/godogen): skills that build Godot 4 projects; needs API keys.
- Godot tooling: Claude-GoDot-MCP, hybridindie/godot-mcp, aigengame/godot-agent ("gda"); pick at most one. Randroids-Dojo/Godot-Claude-Skills is marked deprecated.
- ui-ux-pro-max-skill (github.com/nextlevelbuilder/ui-ux-pro-max-skill): UX guidelines and design data; useful for menus and HUD.
- Curated lists: awesome-claude-code lists; Anthropic's official plugin directory.

---

## 8. Quality and balance

- **Smoke test (`scripts/smoke.sh`):** boot headless, load all data files, validate them, run 20 simulated days with a bot, assert no errors and no soft-locks.
- **Balance simulator (`tools/balance_sim.gd`):** simulate 1,000 runs per bot policy. Targets (tunable):
  - Average run length: about 4 to 5 days for a casual human; best bots reach Day 7 in roughly 5 to 15% of runs.
  - No upgrade or choice that is optimal in more than about 60% of runs.
  - No event card chosen "correct" every time.
- **Device testing:** test on a real Android phone at least every build day. Record FPS and any crash.
- **Soft-lock checklist:** killing the app mid-event, resuming, corrupted save, pressing back, low memory.

---

## 9. Priority plan and timeline

Today is about 21 November 2026. Registration closes 27 Nov. The build window is 30 Nov to 6 Dec.

### 9.1 Before the build window (planning and scaffolding only)

- Owner registers on the Mavuly page by 27 Nov.
- Owner emails or contacts the organizers about AI-tool use and pre-work rules.
- Initialize the repo and docs (section 12). No gameplay code.
- Owner installs Godot, Android SDK, JDK, adb; verify with a blank test project export.
- Draft the art direction and `docs/COPY.md` text lines.

### 9.2 Feature priority

**MUST (core, everything below must work and be stable):**
- Change-giving loop with five passenger types
- Four meters, day structure (Morning/Route/Evening), run end and restart
- 12 event cards, upgrade shop (5 items)
- Save and load, settings (sound toggle, high-contrast)
- Simple but polished UI, sound effects, juice (tap feedback, number pops)
- Android APK that runs on a real phone

**SHOULD:**
- Route selection (3 routes) with different profiles
- Daily seeded route and share score
- Reputation unlocks (liveries, perks)

**STRETCH (only if MUST and SHOULD are stable and tested):**
- Conductor shout-decoding mechanic
- Franchise fork
- Rival conductor interactions
- Music

### 9.3 Day-by-day (30 Nov to 6 Dec)

| Day | Date | Target |
|---|---|---|
| 1 | Mon 30 Nov | Project skeleton, autoloads, one stop with change-giving playable on a phone |
| 2 | Tue 1 Dec | Full route phase (stops), meters, day loop, run end |
| 3 | Wed 2 Dec | Event cards system + 12 cards, evening ledger, shop |
| 4 | Thu 3 Dec | Save/load, juice, sound, UI pass against section 5; first friend playtest |
| 5 | Fri 4 Dec | Balance simulator and tuning, routes and unlocks, daily seed |
| 6 | Sat 5 Dec | Bug bash with qa-breaker, device testing, **feature freeze** |
| 7 | Sun 6 Dec | Final APK, README, demo video, submit **well before 11:59 PM WAT** (aim for afternoon) |

---

## 10. Submission

### 10.1 Required items

- Project name: **Danfo Empire** [ASSUMPTION; confirm with owner]
- Description: 2 to 3 sentences from the pitch.
- Public GitHub repository with the full history, a clear README, and the APK linked from a Release.
- Demo video: MP4, WebM or MOV, up to 300 MB.

### 10.2 README outline (written for judges)

1. Name, pitch, hero screenshot or GIF.
2. Link to the demo video.
3. How to play in three bullets.
4. How to install (APK from Releases) and how to run from source.
5. Features, mapped to the judging criteria (playable, quick to understand, stable, replayable).
6. Tech stack and architecture overview.
7. Credits (link to CREDITS.md).
8. What's next.

### 10.3 Demo video structure (target about 2 to 3 minutes)

- 0:00 to 0:20: hook and what the game is, in one line, showing gameplay immediately.
- 0:20 to 1:50: real gameplay: one full Day, an event card choice, the evening ledger, a failure and a replay.
- 1:50 to 2:20: replay reasons (unlocks, daily route) and one or two technical notes.
- 2:20 to 2:40: what's next.
- Record it twice. Test that it plays on another device before uploading.

---

## 11. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Scope creep from the "spice" list | Hold the priority list in section 9.2; run `cut-scope` at every end-of-day |
| Godot/Android toolchain problems on the owner's machine | Test an empty project export before 30 Nov |
| Game is fun for the team but unclear to strangers | Playtest silently with a stranger by Day 4 |
| Crashes on low-end phones | Device test every day; keep art simple |
| Danfo games already exist | Lean into the people/consequence design, not driving |
| AI-use rules unclear | Ask organizers; adjust Claude Code's role (section 2) |
| Submission-day failure | Submit with hours to spare; keep a backup video |

---

## 12. Your first session (instructions for Claude Code)

Do these steps in order. Use plan mode for step 3.

1. **Read this entire file.** Then summarize in 10 lines what you understood and list anything unclear.
2. **Ask the owner these questions (all [OPEN] items), one short message:**
   - Do you or your friend already know Godot, Unity, or a web stack? What Android phone will you test on? (Confirms or changes the engine in 6.1.)
   - Have you asked the Mavuly organizers whether AI-assisted code is allowed? If not, please do before 30 Nov.
   - Are you registered (deadline 27 Nov)? Is your friend a teammate on the registration?
   - Do you want the full spice list in section 4 or the lean version with the shout-decoding mechanic as the one signature feature?
   - Which licence do you want on the repo (MIT suggested)? What should the repo be named? (`danfo-empire` suggested.)
   - Do you have `gh` (GitHub CLI) installed and authenticated?
3. **Plan the scaffolding** in plan mode. Show the file list you intend to create and wait for approval.
4. **Initialize the repository (scaffolding and documentation only, no gameplay code):**
   - `git init`, create a **public** GitHub repo with the agreed name, set the remote.
   - Create the folder layout in section 6.3 with placeholder `.gitkeep` files where needed.
   - Write `.gitignore` (Godot `.godot/`, builds, `CLAUDE.local.md`, OS files, export credentials, keystores).
   - Write `CLAUDE.md` (section 7.1) and `.claude/rules/*` (7.2).
   - Write `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/DESIGN.md`, `docs/TASKS.md` (copy the day-by-day table), `docs/DECISIONS.md`, `docs/COPY.md` (empty with headings), and save this file as `docs/BRIEF.md`.
   - Write `README.md` with the outline in 10.2 (placeholders for screenshots and video), `CREDITS.md`, and the licence file.
   - Create the skills (7.3) and subagents (7.4) as short but real files. Check the current Claude Code docs for the exact frontmatter fields before writing them.
   - Write `.claude/settings.json` with the Stop hook (7.5) after checking the current hooks docs.
   - Write stub `scripts/smoke.sh` and `scripts/build_apk.sh` (they may only print "not implemented yet" until the build window).
   - Create the empty Godot project (`project.godot` with portrait settings) only if the owner confirms Godot and wants it now; an empty project with no gameplay code is fine.
5. **Verify:** run `/context` to confirm `CLAUDE.md` and rules loaded; run `scripts/smoke.sh`.
6. **Commit** in small logical commits (docs, config, scaffold) and push. Report what exists and what the owner must do manually (install Godot/Android tools, register, contact organizers).
7. **Stop.** Do not write gameplay code until 30 Nov (or until the owner confirms it is allowed). On 30 Nov, start with Day 1 in section 9.3.

---

## 13. Glossary

- **Danfo:** the yellow minibus used for public transport in Lagos.
- **Conductor:** the person who collects fares and calls out stops.
- **Park / motor park:** a bus terminal where buses queue and dues are collected.
- **Agbero / tout:** informal collector of park dues (portray with satire, fictional names).
- **WAT:** West Africa Time (UTC+1).
- **Run / Week / Day:** one playthrough / its 7-day span / a single 3-minute shift.
