# Danfo Empire: Copy

Every line of in-game text. Rules: `.claude/rules/content-tone.md`.

## Main menu

- Title: "Danfo Empire"
- Tagline: "Run a Lagos danfo for one week."
- Button: "Play"; while loading: "Loading…"
- With a saved run: "Continue" (main button) and "New run"

## Morning

- Title: "Day {n}"
- "Where to today?"
- In debt: "In debt: −₦{debt}. Limit ₦{limit}."
- Day 7: "Last day of the week!"
- Route buttons: "{route}" with "{hint}" on a second line
- Route hints: Yaba "Short and easy"; Oshodi "Busy: more money, more trouble"; Ikorodu "Long road, more fuel"; Ojuelegba "Crowded junction, quick fares"; Obalende "Island run: rich fares, strict officers"; Mile 12 "Market traffic: full bus, hard on the bus"; Ojota "Long highway, steady riders"
- Each morning offers 3 of the 7 routes.

## Route: screen text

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
- "{stop}, abeg!"
- "{stop} dey your side?"
- "Drop me for {stop}."

### Student
- "{stop}. Abeg, student price!"
- "Conductor, I be student o. {stop}."

### Elder
- "My son, {stop}. Gently."
- "{stop}, my daughter. Take your time."

### Big-note payer
- "{stop}. Na only this big note I get."
- "Oga, {stop}. Find my change."

### Fake-note payer
- "{stop}! Quick quick, I dey rush."
- "Collect am, {stop}. No wahala."

## Event cards

Card screen: "Not enough cash" (under a choice the player cannot pay for), "Continue", "Spare tyre took the Bus hit!", effect lines "{meter}  ▲ +{n}" / "{meter}  ▼ −{n}" (Cash shows ₦).

Each choice rolls one of 3 results. Follow-ups (karma) come once a run after a choice set their flag.

### Rain starts
- Rain is pouring. People are running for any bus with a roof.
- Choice "Charge rain price": They pay, but they grumble all the way. / Everyone pays double. Nobody says thank you. / A passenger films you. The park is not happy.
- Choice "Same fare, drive slow": Slow trip, more fuel. The passengers thank you. / A pothole hides under the water. The bus hurts, but they love you. / An old woman blesses you loudly the whole way.

### Fuel queue
- Fuel light is on. The only station with fuel has a long queue.
- Choice "Join the queue": Twenty minutes in the line. Two passengers get down and take another bus. / The line moves fast today. Only small grumbling. / Fuel finishes just before you. The next station is dearer.
- Choice "Roadside jerrycan ₦800": Fast, but the fuel is dirty. The engine coughs. / Clean enough. You are back on the road. / Half water. The engine knocks badly.
- Choice "Pay the attendant ₦600 to skip": You jump the line. The queue curses your name. / "Na ₦600? Add something." He takes more. / A queue marshal sees it and reports you to the park.

### Park dues
- A tout blocks your door. "Oga, settle the park first."
- Choice "Pay ₦500": He moves aside. The park is happy with you. / He takes it and asks for "something for the boys". You ignore him. / The Chairman of the Park hears you paid on time.
- Choice "Negotiate ₦200": He takes ₦200 and gives you a long look. / He laughs. "You sabi talk." Fine. / His friends kick your door as you leave.
- Choice "Refuse": Your passengers cheer. The park will remember. / He backs down. The whole bus claps. / They smash your side mirror.

### Roadside check
- Officer Bello flags you down. "Particulars!"
- Choice "Show your papers": He reads every page slowly. Passengers hiss. / All correct. He waves you on, disappointed. / He finds an old sticker and fines you anyway.
- Choice "Settle him ₦500": He waves you on. He will remember your face. / "Na ₦500? My oga go vex." He takes more. / His boss sees it. Now the park knows.
- Choice "Argue your rights": He fines you anyway. Your passengers clap for you. / A crowd gathers. He lets you go to avoid a scene. / He removes your plate number. Expensive day.

### Engine trouble
- Smoke from the engine. The bus coughs to a stop.
- Choice "Call a mechanic ₦900": A roadside mechanic fixes it fast. Some passengers walk away. / He fixes another fault too. The bus feels new. / He finds "another problem". More money.
- Choice "Tie it with wire ₦200": It holds. For now. / Surprisingly strong. You are moving. / It snaps after two streets.
- Choice "Push and pray": The passengers push. Everyone laughs. The engine does not. / It starts! The bus cheers. / Nobody wants to push. You push alone.

### Full bus
- A crowd begs to squeeze in. "Abeg, we go manage!"
- Choice "Let them all in": Full to the door. The springs groan. / Two people on the step. Big money, sad springs. / An officer sees the people hanging out.
- Choice "Seats only": The crowd shouts at you as you leave. / They understand. One even says thank you. / Someone slaps the side of your bus.

### Change wahala
- A passenger swears he paid ₦1000, not ₦500.
- Choice "Give him ₦500": He smiles. You are not sure he was right. / A woman confirms he gave ₦1000. You did right. / He winks at his friend. You have been played.
- Choice "Stand your ground": The whole bus takes his side. / He backs down, then sulks. / He finds the note in his own pocket and says sorry.
- Choice "Split it: ₦250": Nobody is happy. Nobody is angry. / He shakes your hand. Fair is fair. / He wanted all of it. He tells everyone you cheated.

### Forgotten bag
- Someone left a bag under the back seat.
- Choice "Hand it in at the park": The park office is impressed. A passenger says you are too honest. / The owner is already at the park, crying with joy. / The park officer opens it and keeps the snacks.
- Choice "Keep it": There is ₦800 inside. Your passengers saw you. / Only ₦300 and an old phone charger. / Empty, and the whole bus saw you take it.

### Rival conductor
- A rival conductor is shouting your stop and stealing your passengers.
- Choice "Shout louder": You win them back. Your voice is gone. / Your shout is legendary. Full bus. / Shouting match. The park warns both of you.
- Choice "Drop your fare ₦500": Cheaper ride, happier passengers. / Your bus fills first. / Other conductors say you are spoiling the market.
- Choice "Report him to the park ₦300": The Chairman of the Park sorts it out. For a small fee. / He is moved to another stop. / The Chairman is his uncle. Nothing happens.

### Road blocked
- A trailer has fallen across the junction. The road is blocked.
- Choice "Take the long way ₦600": More fuel, but you keep moving. / The long way is clear. Smooth ride. / The long way is blocked too.
- Choice "Wait it out": Stuck in go-slow. Passengers start to complain. / Cleared quickly. Not bad. / It drags on. Some passengers walk.
- Choice "Drive over the median": The passengers love it. The bus does not. / Smooth jump. Everyone screams with joy. / An officer sees you. Fine and a scolding.

### Friend of the park
- The Chairman of the Park's cousin wants a free ride.
- Choice "Free ride": He pats your shoulder. "You be correct guy." / He talks you up to the Chairman. / He brings two friends. Also free.
- Choice "Charge him": He pays. The Chairman hears about it. / He pays and laughs it off. / He refuses to pay and reports you anyway.

### Hit song
- The radio plays a hit song. The whole bus starts singing.
- Choice "Turn it up": The speaker crackles, but the bus is dancing. / Everyone sings the chorus. Best trip this week. / The speaker blows. Silence.
- Choice "Sell mixtape CDs": Some buy. Some just want the song back. / Sold out! / One buyer says the CD is empty.

### New stop, new levy
- At a new stop, a different union wants a levy. "This na our stop."
- Choice "Pay ₦400": They let you load. Peace for today. / They give you a sticker. No more wahala here. / Your own park hears you paid a rival union.
- Choice "Show your park tag": They read it, grumble, and let you pass. / They argue for ten minutes. Passengers hiss. / They do not care about tags. A mirror is gone.
- Choice "Drive past": You skip the stop. Waiting passengers watch you go. / Nobody chases you. / They throw a stone at your back window.

### Road inspector
- A road inspector points at your bus. "Your indicator no dey work."
- Choice "Fix it on the spot ₦600": A roadside electrician fixes it in minutes. / Fixed, and your headlight too. / He takes long. Passengers complain.
- Choice "Settle him ₦400": He waves you on. / "Add for my partner." / A camera crew is filming him. Awkward.
- Choice "Argue": You pay the fine. Passengers admire your nerve. / He gives up. You were right. / He calls a tow truck. You pay big to stop it.

### Okada scratch
- An okada rider cuts in and scratches your bus.
- Choice "Demand he pays": His friends gather. He pays ₦300 to end it. / He pays for the scratch. / Ten okadas surround you. You leave fast.
- Choice "Let it go": Just a scratch. Life goes on. / Passengers praise your calm. / The scratch is a dent.
- Choice "Chase him": You lose him in traffic and scare your passengers. / You catch him at the junction. He pays. / You hit a kerb. An officer sees it all.

### Bus preacher
- A preacher stands up: "Let us pray for this bus!" He wants an offering.
- Choice "Let him preach": You drop ₦100 too. The bus feels blessed. / Half the bus says amen. Good vibes. / Some passengers are not here for church. They complain.
- Choice "Ask him to stop": He sits down, offended. / Passengers clap. He prays against your engine. / He preaches louder, about you.
- Choice "Join in ₦200": You sing along and give ₦200. Loud bus, happy bus. / Full praise session. Everyone is smiling. / You miss a stop while singing.

### Hawker on board
- A hawker with pure water and snacks wants to ride and sell on your bus.
- Choice "Let him sell, take a cut": He sells well. ₦300 for you. / Hot day. Everything sells. / He spills water on a passenger.
- Choice "Charge him full fare": He pays and sells anyway. / "Fair is fair," he says. / He gets down and tells others you are wicked.
- Choice "Buy water for all ₦500": Cold water on a hot day. They love you. / One passenger tips you back. / Half of them were not thirsty.

### Passenger faints
- An elderly passenger feels faint in the heat.
- Choice "Detour to a clinic": She is fine. Her daughter thanks you over and over. / The clinic is close. Quick and kind. / Long detour on a bad road.
- Choice "Water and a fan ₦100": She recovers. Everyone is relieved. / She buys you a drink later. / She still feels bad and gets down.
- Choice "Keep going": The bus is quiet and angry with you. / She is fine, but nobody forgets. / She faints. The park hears about it.

### Flooded road
- Yesterday's rain has flooded the underpass.
- Choice "Drive through": Water gets into the engine. It coughs but goes. / You make it! Passengers cheer. / Stuck in the water. Everyone pushes.
- Choice "Take the long way ₦500": Dry, slow, safe. / Passengers thank you for keeping them dry. / The long way is flooded too.
- Choice "Turn back, refund some": You refund part of the fare. / Most understand. / They want full refunds.

### Pothole
- A pothole as big as a canoe sits in the road.
- Choice "Slow right down": Slow and steady. Some hissing. / Smooth. Nobody notices. / Even slow, it bites.
- Choice "Swerve round it": Sharp turn. A passenger hits the window. / Neat move! / You cut off a truck. Big wahala.
- Choice "Hit it fast": BANG. Something under the bus is loose. / Everyone flies, then laughs. / A hubcap and a passenger's phone are gone.
- Choice "Welder checks the axle ₦600" (repairs Bus): He straightens the axle. The ride is smoother. / He finds a loose bolt too. The bus feels new. / He takes your money and shrugs. "Nothing wrong."

### Loud phone call
- A passenger is shouting on his phone. Others are complaining.
- Choice "Ask him to lower it": He lowers it, but sulks loudly. / Peace returns. You buy him pure water to say thanks. / He shouts at you instead.
- Choice "Turn up the radio": Music drowns him out. Problem solved. / He hangs up and starts dancing. / Now there are two noises.
- Choice "Ignore it": The noise goes on. Everyone blames you. / He finishes quickly. / It is a long call. A very long call.

### Late for exams
- Students are late for an exam. "Abeg carry us, we no get full money!"
- Choice "Half price for all": Half price, full bus, full blessings. / They make it in time and sing for you. / Too many on board. An officer notices.
- Choice "Normal fare only": Some pay. Some run to another bus. / They find the money. / They call you wicked all the way.
- Choice "Leave them": They stare as you drive off. / Another bus carries them. / One of them is your neighbour's son.

### Owner calls
- The bus owner calls. He wants today's money early.
- Choice "Send it now ₦1000": He says thank you. Rare. / He promises to fix the brakes this week. / He asks for more tomorrow too.
- Choice "Promise later": He calls the park to check on you. / He forgets. For now. / He tells the park you are dodging him.
- Choice "Switch off your phone": Twenty missed calls. / Peace and quiet, for now. / He sends a mechanic to "inspect" the bus. Ouch.

### Flat tyre
- A nail in the back tyre. It is going flat.
- Choice "Vulcaniser ₦500" (repairs Bus): Patched in ten minutes, and he checks the other tyres. / He is fast and friendly, and tightens everything. The bus feels better. / He finds two more nails. More money.
- Choice "Drive on it": The rim scrapes. Bad for the bus. / You make it to the next stop. / The tyre shreds.
- Choice "Pump it and pray ₦100": It holds for a while. / It holds all day! / Flat again in five minutes.

### Officer Bello again (karma follow-up: needs bribed)
- Officer Bello waves you down again. "My friend! Same arrangement?"
- Choice "Pay ₦700": The price went up. It always goes up. / He brings a colleague. Two people to settle. / It is a sting. Now the park has your name.
- Choice "Not today": He searches every bag. Everyone is late. / He shrugs. "Next time." / He books you for an old offence.

### The tout is back (karma follow-up: needs haggled_tout)
- The tout is back with two friends. "You owe us from last time."
- Choice "Pay ₦600": They count it twice and let you go. / Debt settled. They respect you now. / They take it and still want more next week.
- Choice "Refuse again": They bang on your bus as you drive off. / They let you go, for now. / They puncture a tyre.

### The bag's owner (karma follow-up: needs kept_bag)
- A woman stops your bus. "My bag! Someone saw you take it."
- Choice "Return it with ₦800": She takes it and leaves without a word. / She forgives you. The bus is impressed. / She tells everyone anyway.
- Choice "Deny it": The whole street is talking about you now. / Nobody can prove it. / Her brother works at the park.

### A thank-you (karma follow-up: needs returned_bag)
- The bag's owner finds you at the park. "God bless you! Take this."
- Choice "Accept the reward": ₦700. A few people mutter. / She insists you take ₦1000. / ₦300 and a long speech.
- Choice "Free ride for her instead": She tells everyone at the park about you. / The Chairman hears too. / She falls asleep and misses her stop.

### They remember (karma follow-up: needs gouged)
- At the bus stop, people point at you: "Na this one dey cheat for rain!"
- Choice "Half price today": They forgive you. Slowly. / They board and laugh about it. / They take the discount and still complain.
- Choice "Ignore them": Nobody from that stop enters your bus. / They forget fast. / A crowd shouts at your bus.

### Loyal riders (karma follow-up: needs kind)
- Passengers remember your kindness. "Na our conductor be this!"
- Choice "Pack them in": A full bus of friends. / They bring their friends too. / Too many friends. The springs cry.
- Choice "Front seats, small discount": Front seats, happy faces. / They promise to ride with you every day. / Someone else wanted the front seat.

### Bad fuel bites (karma follow-up: needs dirty_fuel)
- The cheap fuel is back to haunt you. The engine is choking.
- Choice "Flush the tank ₦1200": Clean fuel, clean engine. / It runs better than before. / It takes long. Passengers leave.
- Choice "Keep driving": Choke, cough, choke. / It clears a bit by itself. / Dead in the middle of the road.

### The Chairman's favour (karma follow-up: needs park_friend)
- The Chairman of the Park sends for you. "You are a loyal man."
- Choice "Take a good loading spot": Front of the queue all day. Other conductors are jealous. / The best spot and a handshake. / Jealous conductors complain to the Chairman.
- Choice "Ask for a soft loan": He lends ₦2000. You owe the park now. / "Pay when you can." / He gives half and tells everyone.

### Slow loading (karma follow-up: needs park_enemy)
- The touts are slow to load your bus. "Wait your turn, big man."
- Choice "Pay ₦800 to make peace": Peace, for now. / The Chairman calls it even. / They take it and still go slow.
- Choice "Load it yourself": Slow loading. Few passengers. / Passengers like that you do it yourself. / A fight starts at your door.

### A senior officer (karma follow-up: needs stood_rights)
- A senior officer recognises you. "You na the one wey no gree pay."
- Choice "Greet him politely": He talks for a while, then waves you through every checkpoint. / He tells his men to leave your bus alone. / He wants to "check" you anyway.
- Choice "Nod and drive on": He nods back. Respect. / He remembers you kindly. / He takes it as an insult. Fine.

### The quick fix fails (karma follow-up: needs cheap_fix)
- Your quick fix from before gives way. The engine dies again.
- Choice "Proper repair ₦1500": Fixed properly this time. / The mechanic finds the real fault. / It takes forever.
- Choice "More wire": Wire on wire. / It holds again! / Smoke everywhere.

### Mechanic friend (karma follow-up: needs good_fix)
- The mechanic you paid fairly flags you down. "Bring the bus, I go check am free."
- Choice "Let him check it": Free check, small fixes, short wait. / He replaces a part for free. / He talks more than he works.
- Choice "No time today": Maybe tomorrow. / A rattle starts that he would have fixed. / Something he warned about breaks.

### Sardine fine (karma follow-up: needs overloaded)
- An officer stops you. "Your bus was full like sardine yesterday."
- Choice "Pay the fine ₦1000": Paid, with a receipt. Rare. / He takes it and lets you go. / No receipt. You wonder where it went.
- Choice "Beg": Long begging. Passengers wait. / He laughs and lets you go. / Begging fails. Bigger fine.

### Honest conductor (karma follow-up: needs fair_dealer)
- Word is out: you are an honest conductor.
- Choice "Enjoy the queue": People wait for your bus on purpose. / Full bus at every stop. / Another conductor spreads a rumour about you.
- Choice "Raise your fare a little": They pay, but they notice. / Honest and pricey. Fine. / You were honest. Now you are greedy.

### You are online (karma follow-up: needs hard_dealer)
- A passenger posted about your bus online. People are talking.
- Choice "Post an apology": Some forgive you. The park thinks you are soft. / The apology goes viral too. Good this time. / Nobody believes it.
- Choice "Ignore it": Fewer people wave you down. / Tomorrow there is a new story. / Even your mother saw it.

### Rival's revenge (karma follow-up: needs rival_war)
- The rival is back with his boys, blocking your stop.
- Choice "Pay them off ₦700": They clear the stop. / They clear the stop and shake your hand. / The park sees you paying another gang.
- Choice "Stand your ground": Pushing and shouting. Your passengers back you. / They back off. / A smashed window.

### A truce (karma follow-up: needs peacemaker)
- A rival conductor offers to share the stop. "Make we no fight."
- Choice "Shake on it": Steady passengers for both of you. / He sends extra passengers your way. / He breaks the deal the next day.
- Choice "No deal": Back to shouting. / He respects it. / His boys scratch your bus.

### Driving complaint (karma follow-up: needs reckless)
- A passenger reported your driving to the park.
- Choice "Apologise to the Chairman": He lets it slide, this time. / He laughs. "Danfo must move." / Fined and warned.
- Choice "Deny it": Nobody believes you. / No proof. Case closed. / There is a video.

### Good name (karma follow-up: needs careful)
- An old woman tells the bus stop: "This one drives with sense!"
- Choice "Give her a free ride": She tells everyone on the way. / She becomes a regular and brings her church group. / She talks the whole way.
- Choice "Wave and drive on": She feels ignored. / She waves back. Small thing. / She tells them you are proud now.

### Party bus (karma follow-up: needs party_bus)
- Young people at the stop shout: "Na the party bus!"
- Choice "Play it loud": Full bus, loud bus. / Best mood in Lagos. / Noise complaint to the park.
- Choice "Keep it calm today": They wanted a party. / Calm is nice too. / They take another bus.

### Council men (karma follow-up: needs hustler)
- Council men stop you. "You dey trade inside bus without permit?"
- Choice "Buy a permit ₦600": A paper you cannot read. Fine. / Official at last. / It takes forever.
- Choice "Deny everything": They search the bus. Passengers are late. / They find nothing. / They find your stock. Seized.

### A son's thanks (karma follow-up: needs helped_sick)
- The fainting woman's son finds you. "You helped my mama!"
- Choice "Accept his gift": ₦1000 and a big hug. You feel shy. / He is a mechanic. Free service! / A bag of oranges and ₦300.
- Choice "Ask him to pray for you": A loud prayer at the park. The touts complain. / Half the park joins in. / Very long prayer. Very loud.

### Bad news travels (karma follow-up: needs ignored_sick)
- People heard you kept driving while a woman fainted.
- Choice "Apologise, free rides today": Slowly, they forgive. / Her family accepts your apology. / Still angry.
- Choice "Say she was fine": Nobody believes you. / It fades. / The park suspends you for an afternoon.

### Happy owner (karma follow-up: needs owner_trust)
- The bus owner is happy with you. "Take the bus for servicing on me."
- Choice "Service it now": Full service. Passengers wait a bit. / New brake pads too! / The mechanic is slow. Long wait.
- Choice "Ask for cash instead": He sends ₦1000. The bus stays tired. / He sends ₦1500. Generous! / He sends ₦300 and a lecture.

### Angry owner (karma follow-up: needs owner_dodge)
- The bus owner turns up at the park. He is not smiling.
- Choice "Pay what you owe ₦1500": He takes it and leaves. / He calms down and buys you lunch. / He takes it and warns you.
- Choice "Beg for time": He takes the keys for an hour. / He gives you one more day. / He shouts at you in front of the whole park.

### The whole class (karma follow-up: needs student_friend)
- The exam students are back with their whole class. "Our conductor!"
- Choice "Carry the whole class": Full bus, full noise, full pocket. / They passed! A celebration ride. / Too many. Something cracks.
- Choice "Only the ones who can pay": Some feel cheated. / Most can pay today. / They call you a fake friend.

## Route-only cards

### Obalende checkpoint (only on obalende)
- Officer Bello's men stop every bus at the Obalende checkpoint.
- Choice "Show your papers": They read every page. Passengers sigh. / "All correct. Move." / They find a small fault and keep you long.
- Choice "Settle them ₦500": Waved through. A passenger shakes her head. / "Na only this?" They take more. / A senior officer sees it. The park hears.
- Choice "Argue your rights": You win, but the officers remember your bus. / Passengers cheer you on. / They impound you for an hour.

### Market day at Mile 12 (only on mile12)
- Traders with heavy loads crowd your door.
- Choice "Load them all, charge for loads": Yams on the roof, pepper on the seats. Good money. / Packed to the roof. The springs groan. / A sack of onions bursts. The bus smells for days.
- Choice "Passengers only": The traders shout after you. / Another bus takes them. Fair enough. / A market leader complains to the park.
- Choice "Hire a loader ₦300": Quick loading, happy traders. / The mama traders bless your bus. / The loader drops a crate on your door.

### Long road to Ikorodu (only on ikorodu)
- The engine is hot after the long highway.
- Choice "Rest the engine": Ten minutes by the road. Passengers grumble. / A cool breeze. Short stop. / It takes forever to cool. Two passengers walk.
- Choice "Push on": Steam from the bonnet, but you make it. / It holds. Just. / The engine cuts out on the bridge.
- Choice "Top up coolant ₦400": Cool engine, smooth ride. / The roadside mechanic tightens a hose too. / Wrong coolant. It boils again.

## Tutorial: first-time tips and How to play
- All tip and guide text is in `data/tips.json` (15 tips, 14 guide sections); edit it there.
- Tip button: "Got it". Main menu: "How to play". Guide: title "How to play", "Show first-time tips again" / "Tips will show again", "Back".

## Running the bus (fare call, seats, fuel, owner)
- Fare call: "Call your fare"; "N waiting · N seats free"; buttons "Cheap ₦200 · 7 board", "Normal ₦300 · 4 board", "High ₦450 · 2 board"
- Day 1 and 2 hint: "High pays · Cheap fills"
- Squeeze toggle: "Squeeze extra riders: ON/OFF" / "More cash · Bus wears · officers likelier"
- Beside the passenger: "+N waiting", "Seats free N/N"; fuel is a gauge in the top bar (can icon, bar, number)
- Exact payer: "Exact fare!", button "Collect ₦250"; Day 1 hint "Tap Collect"
- Empty tank (the bus stops mid-drive, a big card): title "OUT OF FUEL!", "A roadside seller fills your tank for the rest of the trip, at twice the pump price.", "▼ −₦N", "Fill up more in the morning.", button "Pay and go"
- Morning: "Fuel: tank N → N  ·  ₦N  (₦N a unit)" above the tank slider (drag to the level to fill to; starts at enough for the longest route today); routes "Yaba · needs 28 fuel"
- Evening ledger: "Roadside fuel", "Owner's delivery"; warning "Could not pay the owner! Strike N of 3."
- Run end: "The owner took his bus back."

## Your crew (before Day 1)
- Title: "Your crew"; "Reputation: N"; headings "Bus", "Driver"; rows show only art, name and a tag ("✓ Equipped" or "Unlock · N rep"; locked rows are greyed); button "Start the week"
- Tap a row: sheet with the name, its line, for buses "N seats · owner ₦N a day", button "Equip" / "✓ Equipped" / "Unlock · N rep", and "Close"
- Buses and drivers (name / line): see `data/crew.json` — Classic Danfo "Balanced."; Long Body "More riders, more fuel, slower."; Tokunbo Express "Like new, but less cash."; Rickety Rocket "More cash, worn-out bus."; each bus adds "N seats · owner ₦N a day"; Sola the Steady "Patient riders, less wear."; Tunde Speed "Fast trips, more wear."; Chinedu Smooth Talk "More Goodwill, better luck."; Aunty Bisi "Park friend, fewer touts."

## Shop levels and paint
- Tile line (one only): "Next: <next level effect>" (first level: just the effect; at MAX: the owned effect); price or "MAX"
- Buying: "LEVEL 2!", "2 spare tyres", "Fresh paint!"
- Paint heading: "Paint job (one at a time)"; tags "On your bus", "Free", price
- Paints: Danfo yellow "Plain and proud"; Ese Oluwa "More elders, more Goodwill"; Mafo "More students, +1 rider"; No Shaking "More patient riders"
- Level lines are in `data/upgrades.json` (`levels[].desc`)

## Upgrade choices on cards
- Button second line: "Spare tyres: N" or "<Upgrade> · level N"; result: "Your <upgrade> came through!", "Spare tyres left: N"
- Flat tyre: "Put on your spare" / Ten minutes and you are rolling. Good thing you carried it. / Passengers clap. Fastest tyre change in Lagos. / The spare is a bit soft too, but it holds.
- Engine breakdown: "Fix it yourself ₦100" / Your tuned engine only needed a clean. Purring again. / Fixed, but it took a while. Passengers sigh. / You fixed one thing and loosened another.
- Rival conductor: "Out-horn him" / Your horn drowns him out. Passengers come to you. / Even his passengers switch to your bus. / The park chairman hates the noise.
- Change dispute: "Check the cash box" / The box shows ₦500. The whole bus laughs at him. / He grumbles and sits down. / He still swears he paid. Some passengers believe him.
- Passenger faints: "Lay her on the soft seats" / She rests on your new covers and feels better. / Her family thanks you at the park. / She feels better. The covers need a wash.

## Meter levels
Shown on the travel screen at every stop, and in the Route sheet the moment a meter crosses into a level. Format: "Bus 25 · Worn out: slower trips, more breakdowns, more wear, restless riders". Source: `data/meter_effects.json`.
- Goodwill 70+: "Well liked" / "more riders, more patience, fewer fake notes"
- Goodwill 30 or less: "Bad name" / "fewer riders, less patience, more fake notes"
- Bus 70+: "Good shape" / "faster trips, fewer breakdowns"
- Bus 30 or less: "Worn out" / "slower trips, more breakdowns, more wear, restless riders"
- Park 70+: "Park favourite" / "loaded first, fewer touts"
- Park 30 or less: "Park trouble" / "slow loading, more touts"
- Park 90+: "Union is watching" / "at 100 they take your bus"
- Event card, when a meter level made the card more likely: "Park 20 (park trouble) made this more likely"

## Evening

- Title: "Day {n} done"
- "+₦{profit} profit today" / "−₦{loss} loss today"
- "Earned ₦{earned} · Spent ₦{spent} · Details" (tap shows the lines below)
- Ledger lines: "Fares", "Wrong change", "Fuel", "Event cards", each with "▲ +₦{n}" / "▼ −₦{n}"
- Meter lines: "{meter}  ▲ +{n}", "{meter}  ▼ −{n}", "{meter}  no change"
- Warnings: "In debt: −₦{debt}. Limit ₦{limit}.", "{meter} is low!"
- Button: "Next day"

## Run end

- Titles: "Run over", "Week complete!"
- broke: "Debt too deep. The bus is gone."
- no_goodwill: "Nobody enters your bus."
- bus_dead: "Bus breaks down for good."
- park_locked_out: "Locked out of the park."
- park_takeover: "The union takes over your bus."
- owner_took_bus: "The owner took his bus back."
- week_complete: "You survived the week!"
- Badge: "New best!"
- Score card: "Days" "N of 7", "Cash" "₦N", "Reputation" "+N  (total N)"
- Buttons: "Play again", "Main menu"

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

- Top bar button: "II" (pause)
- Pause: title "Paused"; "Settings"; "How to play"; "Main menu" (the run stays saved: Continue picks it up); "Resume"
- Settings (main menu and Pause): title "Settings"; "Sound: On" / "Sound: Off"; "High contrast: On" / "High contrast: Off"; "Back"
- Main menu: "How to play" and "Settings" side by side
- Main menu: "Daily route", or "Daily · best day N" once played today (beside "New run" when a run is saved)
- Run end (daily): "Daily route · 4 Dec"; button "Share result", then "Copied! Paste it anywhere"
- Share text: "Danfo Empire daily route, 4 Dec: survived 5 of 7 days with ₦3,450. Best today: day 6."
- Weather chip (Morning): "Clear day · Normal fares, normal crowds.", "Rain · Fares +20%, riders less patient.", "Rush hour · +1 rider at every stop, fares +10%.", "Fuel scarcity · Fuel costs 50% more today." (data/game.json "weather")
- Big meter change (5+), middle of the screen: "Goodwill ▼ −8"
- First drop tips: "Goodwill 0 means nobody enters your bus.", "Bus 0 means the bus dies for good.", "Park 0 locks you out. Park 100: the union takes your bus."
- Main menu, New run with a saved run: "Start over?", "Your current run is lost.", buttons "Start over", "Cancel"

## Demo video end card (demo APK only, data/demo.json)

- Danfo Empire
- Free on Android
- github.com/karis-cod/DanfoEmpire

## Short text (5 Dec: icons and numbers replace sentences)

Replaces the route hints, weather chip lines, tip lines and How to play pages above.

- Route card: name, then fuel, fare and crowd icons with numbers.
- Weather chip: name, then icons with values (data/game.json "weather" chips).
- Tips: "Pick crew"; "Fuel, route"; "New choices"; "Pick fare"; "Squeeze extras?"; "Tap notes"; "Tap Collect"; "Grant, Refuse?"; "Tap Reject"; "Pick one"; "Green choice"; "Day's profit"; "{strikes} strikes max"; "Red meter!"; "0 = empty bus"; "0 = dead bus"; "Avoid 0, 100"
- How to play: The goal ({days} days, No debt); Meters (0 ends, 0 ends, 0/100 ends, -₦{debt_limit}); Meter levels (70+ helps, 30- hurts); Morning (Buy fuel, Pick route, Day {shop_day} shop); Fare call (High pays, Cheap fills); Seats (Squeeze extras, More wear); Change (Tap notes, Tap back); Passengers (Student discount, Elder patient, Fake note); Fuel (Drive burns, Empty ×{roadside}); Owner (Pay nightly, {strikes} strikes); Event cards (All cost, Some return); Upgrades (New choices, Paint riders); Crew (Earn rep, Unlock more); Winning (Survive {days})
