# Danfo Empire: Tasks

Tick items as they are done. At the end of each day, check what is left against the priority list (PRD section 12) and cut from the bottom.

## Before 30 Nov (setup and planning only, no gameplay code)

### Both
- [ ] Register on the Mavuly page by 27 Nov, both teammates on the form
- [ ] Finish computer setup (Team Guide section 4): Godot 4.7.2, JDK 17, Android SDK, keystore, export templates
- [ ] Blank project exported and running on each phone
- [ ] git and GitHub CLI installed and signed in
- [ ] Agree the open items: submitter, licence, repo name, test phones, scripting split

### Jacob
- [x] Sketch of Morning, Route and Evening screens (`mockups/first_look.png`)
- [x] Write PRD, ARCHITECTURE, DESIGN, TASKS, DECISIONS
- [x] Public GitHub repo exists: `karis-cod/DanfoEmpire` (created by Karris)
- [x] Scaffold folders, `CLAUDE.md`, `.claude/` rules, skills, agents and hooks
- [x] `scripts/smoke.sh` (import + script parse check) and `scripts/build_apk.sh`

### Karris
- [ ] Read the Team Guide and `docs/BRIEF.md`
- [ ] Draft passenger lines and event card text in `docs/COPY.md`
- [ ] Collect palette and style references
- [ ] Review the simplified screen sketches and the [PROPOSED] items in PRD

## Build week

| Day | Date | Jacob (systems, gameplay scenes, builds) | Karris (content, UI, art, testing) |
|---|---|---|---|
| 1 | Mon 30 Nov | Project skeleton, autoloads, Route scene with one stop and change-giving playable on a phone | Top bar and main menu with placeholder art; shared theme; `docs/RULES.md` with 20 worked change examples; 5 passenger types in `passengers.json` |
| 2 | Tue 1 Dec | Full Route scene (4 to 6 stops), four meters, day loop, run end | Morning and Evening layouts; 3 routes in `routes.json`; first palette and bus art; `change.gd` and its tests from the rules sheet |
| 3 | Wed 2 Dec | Event card engine and scene with 12 cards wired up; evening ledger logic; shop logic | 12 event cards in `events.json`; shop screen; card art; meter icons |
| 4 | Thu 3 Dec | Save and load, juice (tap feedback, number pops), sound hooks | Licensed sound effects; UI polish against DESIGN.md; test save/load (empty, corrupted, killed mid-event); first silent playtest |
| 5 | Fri 4 Dec | Balance simulator and tuning; routes and unlocks; daily seed and share | Unlocks screen, livery art, settings screen; check daily seed on both phones; second playtest |
| 6 | Sat 5 Dec | **Feature freeze.** Bug bash, device testing, fix crashes and soft-locks | Test everything on a phone; log bugs with steps; screenshots and GIF |
| 7 | Sun 6 Dec | Final APK, GitHub Release, merge to main | README polish, demo video (record twice), `CREDITS.md`; **submit in the afternoon** |

## Daily routine

1. Morning: `git pull`, read today's row, agree who takes what.
2. Work: small commits, push at least every couple of hours.
3. Evening: both run the latest build on a phone, post what works and what is broken, set tomorrow's top three tasks.

## Submission checklist (Day 7)

- [ ] Project name and 2 to 3 sentence description
- [ ] Public GitHub repo with full commit history
- [ ] README for judges (name, pitch, screenshot/GIF, video link, how to play, how to install, features vs judging criteria, tech, credits, what's next); mention Claude Code use as permitted by the organizers
- [ ] APK on a GitHub Release, tested on a second phone
- [ ] `CREDITS.md` complete, licence file added
- [ ] Demo video (MP4/WebM/MOV, under 300 MB), tested on another device
- [ ] Submitted well before 11:59 PM WAT
