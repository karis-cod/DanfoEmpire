# Danfo Empire: Copy

Every line of in-game text. Owner: Karris. Rules: `.claude/rules/content-tone.md`.

> DRAFT lines marked *(draft, Jacob)* were added on 1 Dec while Karris was off sick, so the Route scene has text. Karris: rewrite freely, then update `data/passengers.json`, `data/routes.json` and `src/scenes/route.gd` to match. `{stop}` is replaced by a stop name.

## Main menu

## Morning

*(draft, Jacob; placeholder overlay in the Route scene)*
- Title: "Day {n}"
- "Where to today?"
- Route buttons: "{route}" with "{hint}" on a second line
- Route hints: Yaba "Short and easy"; Oshodi "Busy: more money, more trouble"; Ikorodu "Long road, more fuel"

## Route: screen text

*(draft, Jacob)*
- "Stop {i} of {n} · {stop}"
- "+{n} waiting"
- "Paid ₦{paid} · Fare ₦{fare}"; fake note: "Paid ₦{paid} (faded note) · Fare ₦{fare}"
- "Give ₦{due}"
- Day 1 hint: "Tap notes to give change"
- Buttons: "Grant −₦{discount}", "Refuse", "Reject note"
- "Exact change! ▲ +₦{fare}"
- "Too much change! ▼ −₦{overpaid}"
- "Fake note! ▼ −₦{loss}"
- "Fake note rejected. They leave."
- "They walked off! ▼ Goodwill"
- Top bar: "Day {n}", "₦{cash}", "Goodwill", "Bus", "Park"
- Passenger tags: "Regular", "Student", "Elder", "Big-note payer", "Fake-note payer"

## Route: passenger lines

### Regular
*(draft, Jacob)*
- "{stop}, abeg!"
- "{stop} dey your side?"
- "Drop me for {stop}."

### Student
*(draft, Jacob)*
- "{stop}. Abeg, student price!"
- "Conductor, I be student o. {stop}."

### Elder
*(draft, Jacob)*
- "My son, {stop}. Gently."
- "{stop}, my daughter. Take your time."

### Big-note payer
*(draft, Jacob)*
- "{stop}. Na only this big note I get."
- "Oga, {stop}. Find my change."

### Fake-note payer
*(draft, Jacob)*
- "{stop}! Quick quick, I dey rush."
- "Collect am, {stop}. No wahala."

## Event cards

## Evening

*(draft, Jacob; placeholder overlay)*
- Title: "Day {n} done"
- "+₦{profit} today" / "−₦{loss} today"
- "Earned ₦{earned} · Spent ₦{spent}"
- Button: "Next day"

## Run end

*(draft, Jacob; placeholder overlay)*
- Titles: "Run over", "Week complete"
- broke: "Debt too deep. The bus is gone."
- no_goodwill: "Nobody enters your bus."
- bus_dead: "Bus breaks down for good."
- park_locked_out: "Locked out of the park."
- park_takeover: "The union takes over your bus."
- week_complete: "You survived the week!"
- "Reached day {n} with ₦{cash}"
- Button: "Play again"

## Shop

## Unlocks

## Settings and pause
