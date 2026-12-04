# Danfo Empire

> Run a Lagos danfo for one week without going broke, losing your passengers, or losing your bus.

A people-and-consequences management game for Android, built for the Mavuly Hackathon 2026. You are the conductor: give the right change, handle touts, officers and breakdowns, and keep your bus on the road for seven days.

<p>
  <img src="docs/media/menu.png" alt="Main menu: the yellow danfo at a Lagos bus stop" width="270">
  <img src="docs/media/route.png" alt="Route screen: an elder paid N500 for a N200 fare, Give N300, four note buttons" width="270">
</p>

**Download (Android):** [64-bit, most phones](https://github.com/karis-cod/DanfoEmpire/releases/latest/download/danfo-empire-64bit.apk) · [32-bit, Android Go and old phones](https://github.com/karis-cod/DanfoEmpire/releases/latest/download/danfo-empire-32bit.apk) · [universal, any phone](https://github.com/karis-cod/DanfoEmpire/releases/latest/download/danfo-empire-universal.apk)

**Demo video:** *link goes here*

## How to play

- Pick your bus and driver, then each morning pick a route and buy fuel. The weather changes fares and tempers.
- At each stop, call the fare: Cheap fills the bus, High earns more but fewer people board.
- Tap note buttons to give each passenger the exact change before their patience runs out. Students ask for a discount; watch for fake notes.
- Between stops, handle event cards: touts, officers, breakdowns, floods, a preacher, a hit song on the radio.
- Pay the owner's delivery every evening, and keep Cash, Goodwill, Bus condition and Park standing out of the red for seven days.

First-time tips teach each thing the first time it happens. "How to play" on the main menu covers every rule.

## Install

- **APK:** download one of the APKs above (or from [Releases](https://github.com/karis-cod/DanfoEmpire/releases)) on your Android phone and tap it. If it is blocked, allow "Install unknown apps" for your browser or file manager. If Play Protect warns about an unknown app, tap More details, then Install anyway.
- **From source:** open the project in Godot 4.7.2 (standard build) and press F5.

## Features and the judging criteria

| Criterion | How Danfo Empire meets it |
|---|---|
| Would people actually play it? | A Lagos everyone recognises: touts, Officer Bello, rain, fuel queues, "Particulars!". Quick change-giving under a patience bar, then choices that cost something every time. Afrobeat music, sounds and tap feedback. |
| Can someone understand it quickly? | One main action per screen and big buttons for one thumb. The first passenger teaches the game ("Give ₦300", tap notes); first-time tips explain each new thing as it happens. |
| Does it run without breaking? | Tested on real Android phones, with small separate builds for 64-bit and 32-bit (Android Go) phones. The game saves at every stop and card and picks up exactly where you left off, even after the app is closed. |
| Is there a reason to play more than once? | 7 routes, 53 event cards with follow-ups from your earlier choices, 4 weather conditions, 4 buses and 4 drivers (half unlocked with reputation), 5 upgrades with 3 levels and 4 paint jobs. A daily route gives everyone the same run each day, with a share text. |

## Tech

Godot 4.7.2, typed GDScript, Mobile renderer, Android APK. Plays fully offline, no ads, no accounts. The Android build sends anonymous session pings (a device id and a session id, nothing else) to the Mavuly Hackathon tracker so the organisers can count real players; with no internet it simply skips them. See `docs/ARCHITECTURE.md`.

Built with Claude Code for AI-assisted coding, as permitted by the organizers. Hero did all the prompting.

## Developer

Hero, solo: systems, screens, content, art, builds and testing.

## Credits

See [CREDITS.md](CREDITS.md).

## What's next

- Play Store release.
- More routes and route-only cards.
- Rival conductors and a franchise choice mid-week.
- Daily-route leaderboard.

## Licence

Code and own art: MIT (see [LICENSE](LICENSE)). Third-party icons, sounds, music and fonts keep their own licences, listed in [CREDITS.md](CREDITS.md).
