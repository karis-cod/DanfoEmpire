# Danfo Empire: Product Requirements (PRD)

Source: `docs/BRIEF.md` (master brief).
Tags: **[DECIDED]** settled. **[PROPOSED]** suggested, not confirmed yet. **[OPEN]** not answered yet.

## 1. Pitch

> Run a Lagos danfo for one week without going broke, losing your passengers, or losing your bus.

A people-and-consequences management game for Android, not a driving game. **[DECIDED]**

## 2. Goal and judging

Goal: top 3 at the Mavuly Hackathon 2026. Submission closes 6 Dec 2026, 11:59 PM WAT.

We build to the four judging questions:

| Judging question | What it means for us |
|---|---|
| Would people actually play it? | The change-giving loop must feel good in the first minute. |
| Can someone understand it quickly? | One main action per screen. No tutorial wall. The first passenger teaches the game. |
| Does it run without breaking? | Tested on a real low-to-mid Android phone every build day. |
| Is there a reason to play more than once? | Different events and routes each run, a daily route, unlocks. |

## 3. Player

Anyone with an Android phone, especially Nigerian players who know danfos. Plays in short sessions, one thumb, portrait.

## 4. Structure of a run

- A **run** is one **Week** of up to 7 **Days**. It ends early if a meter hits a limit.
- A **Day** lasts about 3 real minutes:

| Phase | Length | What the player does |
|---|---|---|
| Morning | ~20 s | Sees today's condition, picks a route. From Day 2: can open the shop. |
| Route | ~120 s | 4 to 6 stops. Gives change to passengers. 2 to 3 event cards between stops. |
| Evening | ~20 s | Sees the day's profit and meter changes. Taps Next day. |

- Between runs: spend Reputation on unlocks, see best scores, play the daily route.

## 5. The four meters

| Meter | Range | Run ends when |
|---|---|---|
| Cash (₦) | whole naira, can go negative | Debt is past the debt limit at the end of a day |
| Goodwill | 0 to 100 | It reaches 0: "Nobody enters your bus" |
| Bus condition | 0 to 100 | It reaches 0: "Bus breaks down for good" |
| Park standing | 0 to 100 | It reaches 0 (locked out of the park) or 100 (the union takes over your bus) |

The economy should feel squeezed. Every choice costs something. There is no free option.

## 6. Core loop: giving change (Route phase)

- **[PROPOSED]** One passenger at a time at the front; others shown as "+2 waiting".
- The screen shows: what they paid, the fare, and the headline **"Give ₦150"**.
- The player taps note buttons (₦50, ₦100, ₦200, ₦500) to build the change.
- Exact change completes the passenger automatically.
- Too much change: Cash loss.
- Patience runs out: the passenger walks off, Goodwill loss.
- **[PROPOSED]** Tapping a note already given takes it back (no separate Undo button).

### Passenger types (MVP)

| Type | What is different | Extra control |
|---|---|---|
| Regular | Nothing | none |
| Student | Asks for a discount | Grant (+Goodwill, −Cash) / Refuse |
| Elder | Longer patience, bigger Goodwill swings | none |
| Big-note payer | Pays with a large note, harder change | none |
| Fake-note payer | The note has a visual tell | Reject button appears only for this passenger |

Fares rise with rain, rush hour and fuel scarcity. Higher fares lower patience.

## 7. Event cards

A card shows a situation, an icon, and 2 or 3 choices. Choices change meters and can set flags that cause follow-up cards later in the run. All cards live in `data/events.json`.

MVP set (12): rain starts; fuel queue; park dues from a tout; roadside officer; small breakdown; overloaded bus request; dispute over change; forgotten bag; rival conductor poaches your stop; blocked road; free ride for a friend of the park; radio plays a hit song.

Rule: corruption and bribery never pay off without a cost.

## 8. Shop (MVP)

| Upgrade | Effect |
|---|---|
| Seat covers | More Goodwill gained |
| Engine tune | Lower breakdown chance |
| Loud horn | Faster pickups, small Goodwill loss |
| Spare tyre | Absorbs one Bus condition hit |
| Cash box | Smaller wrong-change losses |

**[PROPOSED]** The shop is hidden on Day 1 and opens from a button in the Morning screen from Day 2.
Prices and effects are placeholders, tuned with the balance simulator.

## 9. Routes

Real Lagos area names for flavour: Yaba, Oshodi, Ojuelegba, Obalende, Ikorodu, Mile 12, Ojota. Each route has stops, a fare range and a hazard profile. MVP: 3 routes, for example:

| Route | One-line hint shown to the player |
|---|---|
| Yaba | Short and easy |
| Oshodi | Busy: more money, more trouble |
| Ikorodu | Long road, more fuel |

## 10. Replay value

- Different events, passengers and conditions every run.
- **Daily route [DECIDED]:** a seeded run, the same for everyone on a date, with a share-score text through the phone's share sheet.
- **Reputation** earned at the end of a run unlocks routes, bus slogans (for example "Ese Oluwa", "Mafo") and conductor perks.
- **[PROPOSED]** Unlocks are shown at the end of a run, not every evening.

## 11. Screens

10 layouts. Each layout has several states (things shown, hidden or changed). In Godot, one layout = one scene.

| # | Screen | Key states to design |
|---|---|---|
| 1 | Main menu | first launch; Continue available; daily already played; new unlock badge |
| 2 | Morning | Day 1 (routes only); Day 2+ (Shop button); locked route; in debt; Day 7 |
| 3 | Shop **[PROPOSED]** | affordable; too expensive; owned; spare tyre used |
| 4 | Route | 5 passenger types; exact change; overpaid; walked off; stop cleared; first-passenger hint; meter in danger; rain |
| 5 | Event card | choosing; result; choice not affordable |
| 6 | Evening | profit; loss; near debt limit; meter in danger; Day 7 ("See results") |
| 7 | Run end | 5 failure reasons; week complete; new best; share (daily) |
| 8 | Settings | sound on/off; high-contrast on/off |
| 9 | Unlocks | can buy; not enough points; equipped |
| 10 | Pause **[PROPOSED]** | pause menu; "Quit run?" confirmation (also on Android Back) |

The always-visible top bar (cash and three meter bars) is part of screens 2 to 6, not a screen.
First sketches of Morning, Route and Evening: `mockups/first_look.png`.

## 12. Scope and priority

**Must:** change-giving with 5 passenger types; four meters and the Morning/Route/Evening loop; run end and restart; 12 event cards; 5-item shop; save and load; settings (sound, high-contrast); clean UI with sound and tap feedback; APK running on a real phone.

**Should:** 3 routes with different profiles; daily seeded route with share; reputation unlocks.

**Stretch:** conductor-shout decoding; franchise fork around Day 4; rival conductors; music.

Cut from the bottom when time runs out.

## 13. Not doing

No driving. No accounts, ads or analytics. The only network code is the Mavuly Hackathon session tracker (Android only, see `docs/ARCHITECTURE.md`). No real politicians, brands or named people. No landscape mode.

## 14. Content rules

PG. Satire of the system, not of poor people. Fictional names for officials ("Officer Bello", "Chairman of the Park"). Light, authentic Pidgin in passenger lines. Every line of text lives in `docs/COPY.md`.

## 15. Success targets

- A stranger understands the first passenger with no explanation.
- A casual player lasts about 4 to 5 days.
- The best bots reach Day 7 in about 5 to 15% of runs.
- No upgrade or choice is best in more than about 60% of runs.
- Steady 60 FPS and no crash on the test phone.

## 16. Open questions

- **[OPEN]** May work start before 30 Nov? Until confirmed: planning and setup only.
- **[DECIDED]** Hero submits the entry (solo project).
- **[DECIDED]** Licence: MIT (`LICENSE`). Repo: `karis-cod/DanfoEmpire`.
- **[OPEN]** Which phones to test on.
- **[OPEN]** Debt limit value.
