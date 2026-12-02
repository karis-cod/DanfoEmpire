# Danfo Empire: Copy

Every line of in-game text. Owner: Karris. Rules: `.claude/rules/content-tone.md`.

> DRAFT lines marked *(draft, Hero)* were added on 1 Dec while Karris is not available yet, so the Route scene has text. Karris: rewrite freely, then update `data/passengers.json`, `data/routes.json` and `src/scenes/route.gd` to match. `{stop}` is replaced by a stop name.

## Main menu

- Title: "Danfo Empire"
- Tagline: "Run a Lagos danfo for one week."
- Button: "Play"; while loading: "Loading…"

## Morning

*(draft, Hero)*
- Title: "Day {n}"
- "Where to today?"
- In debt: "In debt: −₦{debt}. Limit ₦{limit}."
- Day 7: "Last day of the week!"
- Route buttons: "{route}" with "{hint}" on a second line
- Route hints: Yaba "Short and easy"; Oshodi "Busy: more money, more trouble"; Ikorodu "Long road, more fuel"; Ojuelegba "Crowded junction, quick fares"; Obalende "Island run: rich fares, strict officers"; Mile 12 "Market traffic: full bus, hard on the bus"; Ojota "Long highway, steady riders"
- Each morning offers 3 of the 7 routes.

## Route: screen text

*(draft, Hero)*
- "Stop {i} of {n} · {stop}"
- "+{n} waiting"
- "Paid ₦{paid} · Fare ₦{fare}"
- Request row under the price: student "Wants ₦{discount} off" with "Grant" / "Refuse"; fake note "Faded note!" with "Reject"
- Between stops: "On the way to {stop}…"
- "Give ₦{due}"
- Day 1 hint: "Tap notes to give change"
- "Exact change! ▲ +₦{fare}"
- "Too much change! ▼ −₦{overpaid}"
- "Fake note! ▼ −₦{loss}"
- "Fake note rejected. They leave."
- "They walked off! ▼ Goodwill"
- Top bar: "Day {n}", "₦{cash}", "Goodwill", "Bus", "Park"
- Passenger tags: "Regular", "Student", "Elder", "Big-note payer", "Fake-note payer"

## Route: passenger lines

### Regular
*(draft, Hero)*
- "{stop}, abeg!"
- "{stop} dey your side?"
- "Drop me for {stop}."

### Student
*(draft, Hero)*
- "{stop}. Abeg, student price!"
- "Conductor, I be student o. {stop}."

### Elder
*(draft, Hero)*
- "My son, {stop}. Gently."
- "{stop}, my daughter. Take your time."

### Big-note payer
*(draft, Hero)*
- "{stop}. Na only this big note I get."
- "Oga, {stop}. Find my change."

### Fake-note payer
*(draft, Hero)*
- "{stop}! Quick quick, I dey rush."
- "Collect am, {stop}. No wahala."

## Event cards

Card screen: "Not enough cash" (under a choice the player cannot pay for), "Continue", "Spare tyre took the Bus hit!", effect lines "{meter}  ▲ +{n}" / "{meter}  ▼ −{n}" (Cash shows ₦).

### Rain starts
- Rain is pouring. People are running for any bus with a roof.
- Choice "Charge rain price": They pay, but they grumble all the way.
- Choice "Same fare, drive slow": Slow trip, more fuel. The passengers thank you.

### Fuel queue
- Fuel light is on. The only station with fuel has a long queue.
- Choice "Join the queue": Twenty minutes in the line. Two passengers get down and take another bus.
- Choice "Buy from a roadside jerrycan": Fast, but the fuel is dirty. The engine coughs.
- Choice "Pay the attendant ₦600 to skip": You jump the line. The queue curses your name.

### Park dues
- A tout blocks your door. "Oga, settle the park first."
- Choice "Pay ₦500": He moves aside. The park is happy with you.
- Choice "Negotiate": He takes ₦200 and gives you a long look.
- Choice "Refuse": Your passengers cheer. The park will remember.

### Roadside check
- Officer Bello flags you down. "Particulars!"
- Choice "Show your papers": He reads every page slowly. Passengers hiss and check their watches.
- Choice "Settle him ₦500": He waves you on. He will remember your face.
- Choice "Argue your rights": He fines you anyway. Your passengers clap for you.

### Engine trouble
- Smoke from the engine. The bus coughs to a stop.
- Choice "Call a mechanic ₦900": A roadside mechanic fixes it fast. Some passengers walk away.
- Choice "Tie it with wire": It holds. For now.
- Choice "Push and pray": The passengers push. Everyone laughs. The engine does not.

### Full bus
- A crowd begs to squeeze in. "Abeg, we go manage!"
- Choice "Let them all in": Full to the door. The springs groan.
- Choice "Seats only": The crowd shouts at you as you leave.

### Change wahala
- A passenger swears he paid ₦1000, not ₦500.
- Choice "Give him ₦500": He smiles. You are not sure he was right.
- Choice "Stand your ground": The whole bus takes his side.
- Choice "Split it: ₦250": Nobody is happy. Nobody is angry.

### Forgotten bag
- Someone left a bag under the back seat.
- Choice "Hand it in at the park": The park office is impressed. A passenger says you are too honest for this job.
- Choice "Keep it": There is ₦800 inside. Your passengers saw you.

### Rival conductor
- A rival conductor is shouting your stop and stealing your passengers.
- Choice "Shout louder": You win them back. Your voice is gone.
- Choice "Drop your fare": Cheaper ride, happier passengers.
- Choice "Report him to the park ₦300": The Chairman of the Park sorts it out. For a small fee.

### Road blocked
- A trailer has fallen across the junction. The road is blocked.
- Choice "Take the long way": More fuel, but you keep moving.
- Choice "Wait it out": Stuck in go-slow. Passengers start to complain.
- Choice "Drive over the median": The passengers love it. The bus does not.

### Friend of the park
- The Chairman of the Park's cousin wants a free ride.
- Choice "Free ride": He pats your shoulder. "You be correct guy."
- Choice "Charge him": He pays. The Chairman hears about it.

### Hit song
- The radio plays a hit song. The whole bus starts singing.
- Choice "Turn it up": The speaker crackles, but the bus is dancing.
- Choice "Sell mixtape CDs": Some buy. Some just want the song back.

### The tout is back (follow-up: needs haggled_tout)
- The tout is back with two friends. "You owe us from last time."
- Choice "Pay ₦600": They count it twice and let you go.
- Choice "Refuse again": They bang on your bus as you drive off.

### Officer Bello again (follow-up: needs bribed_officer)
- Officer Bello waves you down again. "My friend! Same arrangement?"
- Choice "Pay ₦700": The price went up. It always goes up.
- Choice "Not today": He searches every bag. Everyone is late.

### The bag's owner (follow-up: needs kept_bag)
- A woman stops your bus. "My bag! Someone saw you take it."
- Choice "Return it with the ₦800": She takes it and leaves without a word.
- Choice "Deny it": The whole street is talking about you now.

### A thank-you (follow-up: needs returned_bag)
- The bag's owner finds you at the park. "God bless you! Take this."
- Choice "Accept ₦700": She thanks you. A few people mutter.
- Choice "Give her a free ride instead": She tells everyone at the park about you.

## Evening

*(draft, Hero)*
- Title: "Day {n} done"
- "+₦{profit} profit today" / "−₦{loss} loss today"
- "Earned ₦{earned} · Spent ₦{spent} · Details" (tap shows the lines below)
- Ledger lines: "Fares", "Wrong change", "Fuel", "Event cards", each with "▲ +₦{n}" / "▼ −₦{n}"
- Meter lines: "{meter}  ▲ +{n}", "{meter}  ▼ −{n}", "{meter}  no change"
- Warnings: "In debt: −₦{debt}. Limit ₦{limit}.", "{meter} is low!"
- Button: "Next day"

## Run end

*(draft, Hero; placeholder overlay)*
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

- Title: "Shop"
- Morning button (Day 2+): "Shop"
- Buttons: "₦{price}", "Owned", "Back"
- Used spare tyre: "{desc} (used: buy another)"
- Seat covers: "+1 on every Goodwill gain"
- Engine tune: "Breakdowns are much rarer"
- Loud horn: "+1 passenger a stop, −2 Goodwill a day"
- Spare tyre: "Takes the next Bus hit from a card"
- Cash box: "Halves wrong-change losses"

## Unlocks

## Settings and pause
