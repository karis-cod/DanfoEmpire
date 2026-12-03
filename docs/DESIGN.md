# Danfo Empire: Design

Art direction, UI rules, screens, sound and text tone. Karris owns the look; this file records what we agreed.
Reference sketches: `mockups/first_look.png` (Morning, Route, Evening), approved 23 Nov 2026.

## 1. The one rule

**One main action per screen.** If a player has to read more than one line to know what to do, the screen has too much on it. Secondary things go behind a button, to a later day, or to the pause menu.

## 2. Look

- Flat, simple shapes. No heavy textures. Placeholder art first, polish later.
- Lagos at a glance: yellow danfo with black stripes, skyline with lit windows, motor park banner.
- Time of day tells the phase: bright morning sky, day street, purple-orange evening.

### Palette

| Name | Hex | Use |
|---|---|---|
| Danfo yellow | `#F7C600` | Main buttons, highlights, cash |
| Ink | `#16130F` | Top bar, dark text, dark buttons |
| Dark | `#221D17` | Route screen bottom sheet |
| Cream | `#F6ECD9` | Bottom sheets |
| Paper | `#FFFAF0` | Cards and panels |
| Sand | `#E6D3B3` | Text on dark backgrounds, borders |
| Muted | `#6A5B4A` | Secondary text (darkened 2 Dec for 4.5:1 on Cream) |
| Good | `#1F7A45` | Gains (always with a "+" or ▲) |
| Bad | `#B3261E` | Losses (always with a "−" or ▼) |
| Good light | `#5BD69A` | Gains on dark backgrounds (top bar, route sheet) |
| Bad light | `#FF7A6B` | Losses on dark backgrounds |

Note buttons use their own colours (₦50 teal, ₦100 purple, ₦200 green, ₦500 blue). They are stylised, not copies of real banknotes.

### Text

- Danfo (Afrotype, OFL) for the logo, screen titles ("DAY 2", "SHOP") and the bus slogan only. Baloo 2 (OFL) for all other text; numbers and lines the player acts on ("Give ₦150", cash, profit, card titles) use Baloo 2 ExtraBold so they read at a glance. Both trimmed to the characters the game uses.
- Tokens, sizes and the theme live in `src/ui/ui.gd`; `tools/build_theme.gd` writes `src/ui/theme.tres`.
- Big numbers carry the screen: cash in the top bar, "Give ₦150", "+₦7,400".
- Contrast at least 4.5:1 for normal text. White on note colours is only for large bold text.

## 3. Layout rules

- Portrait, 1080×1920 base. Respect notches and safe areas.
- **Top bar** (screens 2 to 6): Day number, cash, and three meter rows (icon, bar, number).
- **Thumb zone:** the main action is always in the lower third.
- Touch targets at least 48dp (about 126 px at the 1080 base), with gaps so buttons never touch.
- Never use colour alone: every meter has an icon and a number; gains and losses have a sign and an arrow.

## 4. Screens

| Screen | The one thing on it | Main action |
|---|---|---|
| Main menu | Logo and the bus | Play |
| Morning | "Where to today?" with three route buttons and one weather chip | Tap a route (starts the day) |
| Shop (Day 2+) | Five upgrade tiles | Buy, then Back |
| Route | One passenger, "Give ₦X" | Tap note buttons |
| Event card | One situation with an icon | Tap one of 2 or 3 choices |
| Evening | "+₦7,400 profit today", earned and spent, meter changes | Next day |
| Run end | Why it ended, score | Play again (Share on the daily route) |
| Settings | Sound, high-contrast | Toggle |
| Unlocks | Routes, slogans, perks | Buy or equip |
| Pause | Resume, Settings, Quit run | Resume |

Full list of states per screen: `docs/PRD.md` section 11.

### Route screen details

- Front passenger large in the middle with a speech bubble ("Ilupeju, abeg!"). Others small and dimmed with a "+2 waiting" tag.
- Patience bar across the top of the bottom sheet.
- Panel: "Paid ₦500 · Fare ₦350", then "Give ₦150" in large type, then the notes given so far.
- Four large note buttons. Hint below on Day 1: "Tap notes to give change".
- Student: Grant and Refuse buttons replace the hint. Fake note: a Reject button appears. Nothing else gets extra buttons.

## 5. Feel ("juice")

- Every tap answers in under 100 ms: button press animation, a sound, a short vibration where available.
- Exact change: coin sound, a quick "+₦" pop, the passenger walks into the bus.
- Overpaid: error sound, the lost amount pops in red.
- Passenger walks off: they turn and leave, Goodwill bar shakes.
- Meter in danger (20 or below): its bar turns red and pulses.

## 6. Sound

Short effects only for the MVP: `tap`, `coin`, `error`, `horn`, `card`, `day_end`. Music is a stretch goal. Every file comes from a source with a clear licence and is logged in `CREDITS.md`.

## 7. Accessibility

- High-contrast mode in Settings (theme swap, no layout change).
- Icons and numbers, never colour alone.
- Large type for everything the player must act on.

## 8. Text and tone

- PG. Satire of the system, not of poor people.
- Fictional officials only: "Officer Bello", "Chairman of the Park".
- Light, authentic Pidgin in passenger lines; short lines (one bubble, a few words).
- Every line of in-game text lives in `docs/COPY.md` (Karris).

## 9. Not yet decided

- **[OPEN]** Final font.
- **[OPEN]** Passenger art style beyond the placeholder figures.
- **[OPEN]** Event card art.
- **[OPEN]** App icon.
