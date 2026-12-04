# Plain test runner, no addon needed. Runs as a scene so autoloads are live
# (a -s script compiles before autoloads exist: "Identifier not found: GameState").
# Run: "$GODOT" --headless --path . res://tests/run_tests.tscn
# Add one check_* function per worked example from docs/RULES.md.
# smoke.sh runs this scene automatically.
extends Node

var _failures: int = 0
var _checks: int = 0
var _days_ended: int = 0
var _left: int = 0
var _result: String = ""
var _ledger: Dictionary = {}

# docs/RULES.md section 3: [paid, fare, fake, taps, result, cash].
# Taps: +n gives a note, -n takes one back, "R" rejects, "W" walks off.
const RULES_EXAMPLES: Array = [
	[500, 350, false, [100, 50], "exact", 350],
	[200, 150, false, [50], "exact", 150],
	[1000, 650, false, [200, 100, 50], "exact", 650],
	[500, 350, false, [100, "W", 50], "walked_off", 0],
	[200, 150, false, [100], "overpaid", 100],
	[500, 350, false, [200], "overpaid", 300],
	[1000, 300, false, [500, 500], "overpaid", 0],
	[1000, 400, false, [500, 200], "overpaid", 300],
	[500, 450, false, [100], "overpaid", 400],
	[1000, 600, false, [500, 500], "overpaid", 500],
	[500, 300, false, [100, -100, 200], "exact", 300],
	[1000, 350, false, [500, 100, -100, 100, 50], "exact", 350],
	[500, 350, false, [-100, 100, 50], "exact", 350],
	[1000, 300, true, [500, 200], "accepted_fake", -700],
	[1000, 300, true, [500, 500], "accepted_fake", -1000],
	[1000, 400, true, ["R"], "rejected_fake", 0],
	[1000, 400, true, [500, "R"], "rejected_fake", 0],
	[500, 350, false, ["R", 100, 50], "exact", 350],
	[200, 100, false, [100], "exact", 100],
	[1000, 150, false, [500, 200, 100, 50], "exact", 150],
]


const TEST_SAVE: String = "user://test_save.json"


func _ready() -> void:
	SaveStore.path = TEST_SAVE  # never touch the real save
	_run()
	DirAccess.remove_absolute(TEST_SAVE)
	print("tests: ", _checks, " checks, ", _failures, " failed")
	get_tree().quit(1 if _failures > 0 else 0)


func _run() -> void:
	check_harness()
	EventBus.passenger_served.connect(func(r: String) -> void: _result = r)
	check_change()
	check_rules_examples()
	EventBus.day_ended.connect(func(l: Dictionary) -> void:
		_days_ended += 1
		_ledger = l)
	EventBus.passenger_left.connect(func(_id: String) -> void: _left += 1)
	check_fake_and_meters()
	check_walk_off()
	check_full_day()
	check_bot_week()
	check_events_data()
	check_event_choices()
	check_shop()
	check_save()
	check_meter_levels()
	check_crew()
	check_management()
	check_tips()
	check_touch_scroll()
	check_repairs()
	check_pause_and_run_end()
	check_polish()


# change.gd examples (more in check_rules_examples, from docs/RULES.md).
func check_change() -> void:
	GameState.reset()
	var c: Change = Change.new()
	c.begin(500, 350)
	expect_equal(c.due, 150, "due 500 paid 350 fare")
	c.add_note(100)
	expect_equal(c.done, false, "100 of 150 not done")
	c.add_note(50)
	expect_equal(c.done, true, "100+50 exact")
	expect_equal(GameState.cash, 350, "exact change earns the fare")
	GameState.reset()
	c.begin(200, 150)
	c.add_note(100)
	expect_equal(GameState.cash, 100, "overpay by 50 costs 50")
	GameState.reset()
	c.begin(500, 350)
	c.add_note(100)
	c.remove_note(100)
	expect_equal(c.total(), 0, "tap given note takes it back")


func check_fake_and_meters() -> void:
	GameState.reset()
	var meters: Meters = Meters.new()
	var c: Change = Change.new()
	EventBus.passenger_arrived.emit({"paid": 1000, "fare": 300, "fake": true})
	c.add_note(500)
	c.add_note(200)
	expect_equal(GameState.cash, -700, "accepting a fake note loses all the change")
	EventBus.passenger_arrived.emit({"paid": 1000, "fare": 300, "fake": true})
	c.reject_note()
	expect_equal(c.done, true, "reject ends a fake-note passenger")
	expect_equal(GameState.cash, -700, "reject costs no cash")
	GameState.apply({"goodwill": 500, "bus": -500})
	expect_equal(GameState.goodwill, 100, "goodwill clamps at 100")
	expect_equal(GameState.ended_reason, "bus_dead", "bus at 0 ends the run")
	meters = null


# One passenger, no notes given: patience runs out, Goodwill drops, next one comes.
func check_walk_off() -> void:
	var loop: DayLoop = DayLoop.new()
	var meters: Meters = Meters.new()
	var pax: Passengers = Passengers.new()
	loop.start_run(false)
	Rng.seed_with(7)
	loop.choose_route("yaba")
	var goodwill: int = GameState.goodwill
	var before: int = _left
	for i: int in 200:
		if pax.awaiting_call:
			pax.call_fare("normal")
		pax.tick(0.1)
	expect_equal(_left > before, true, "a passenger walks off when ignored")
	expect_equal(GameState.goodwill < goodwill, true, "walk-off costs goodwill")
	meters = null


# A perfect bot finishes a Yaba day: earns fares, bus wears, cards show, the ledger adds up.
func check_full_day() -> void:
	var loop: DayLoop = DayLoop.new()
	var meters: Meters = Meters.new()
	var pax: Passengers = Passengers.new()
	var c: Change = Change.new()
	var ev: Events = Events.new()
	var cards: Array[int] = [0]
	EventBus.event_card_shown.connect(func(_id: String) -> void: cards[0] += 1)
	loop.start_run(false, "classic", "tunde")  # Tunde wears the bus: wear always shows
	Rng.seed_with(11)
	var cash: int = GameState.cash
	var bus: int = GameState.bus
	var days: int = _days_ended
	loop.choose_route("yaba")
	_play_until_day_end(pax, c, ev, days)
	expect_equal(_days_ended, days + 1, "day ends after the last stop")
	expect_equal(GameState.bus < bus, true, "bus wears per stop")
	expect_equal(cards[0] >= 2, true, "at least 2 event cards in a day")
	expect_equal(int(_ledger["earned"]) - int(_ledger["spent"]), GameState.cash - cash, "ledger adds up to the cash change")
	var fares: int = 0
	var costs: int = 0
	for line: Dictionary in _ledger["lines"]:
		if line["id"] == "fares":
			fares = int(line["amount"])
		elif line["id"] in ["fuel", "roadside_fuel", "delivery"]:
			costs -= int(line["amount"])
	expect_equal(fares > costs, true, "perfect change earns more than fuel and the owner's delivery")
	meters = null


# Bot plays whole weeks on every route: the run always ends, never soft-locks.
func check_bot_week() -> void:
	var loop: DayLoop = DayLoop.new()
	var meters: Meters = Meters.new()
	var pax: Passengers = Passengers.new()
	var c: Change = Change.new()
	var ev: Events = Events.new()
	for route: String in ["yaba", "oshodi", "ikorodu", "ojuelegba", "obalende", "mile12", "ojota"]:
		loop.start_run(false)
		Rng.seed_with(route.hash())
		for d: int in 10:
			if GameState.ended_reason != "":
				break
			loop.choose_route(route)
			_play_until_day_end(pax, c, ev, _days_ended)
			loop.next_day()
		expect_equal(GameState.ended_reason != "", true, "run on %s ends (day %d)" % [route, GameState.day])
	meters = null


# Greedy perfect bot: rejects fakes, refuses discounts, largest note that fits,
# first affordable card choice.
func _play_until_day_end(pax: Passengers, c: Change, ev: Events, days: int) -> void:
	for i: int in 5000:
		if _days_ended > days or GameState.ended_reason != "":
			return
		_bot_step(pax, c, ev)
	expect_equal(true, false, "soft-lock: day never ended")


func _bot_step(pax: Passengers, c: Change, ev: Events) -> void:
	var notes: Array = Data.game()["notes"] as Array
	if not ev.current.is_empty():
		var pick: int = 0
		while not ev.can_afford(pick):
			pick += 1
		ev.choose(pick)
	elif pax.awaiting_call:
		pax.call_fare("normal")
	elif not pax.current.is_empty() and not c.done:
		if bool(pax.current.get("exact", false)):
			c.collect()
		elif bool(pax.current["fake"]):
			c.reject_note()
		elif int(pax.current["discount"]) > 0 and not bool(pax.current["decided"]):
			pax.refuse_discount()
		else:
			for j: int in range(notes.size() - 1, -1, -1):
				if int(notes[j]) <= c.due - c.total():
					c.add_note(int(notes[j]))
					break
	pax.tick(0.1)


# Save and load: a damaged file never crashes; Continue resumes the exact card, evening or
# stop with the same state and dice, and the ledger still adds up; settings and the best
# day outlive the run; the run is deleted when it ends.
# Meter levels (data/meter_effects.json): data rules, then each level changes what it says.
func check_meter_levels() -> void:
	var known: Array[String] = ["extra_riders", "first_stop_riders", "patience_pct", "travel_pct",
		"breakdown_weight", "wear"]
	for t: Dictionary in Data.load_file("passengers")["types"]:
		known.append("type_weight_" + str(t["id"]))
	for icon: String in IconArt.ICONS:
		known.append("card_weight_" + icon)
	for l: Dictionary in Data.load_file("meter_effects")["levels"]:
		var id: String = str(l.get("id", "?"))
		expect_equal(str(l.get("meter", "")) in GameState.METERS, true, "%s: meter is goodwill, bus or park" % id)
		expect_equal(l.has("above") != l.has("below"), true, "%s: above or below" % id)
		expect_equal(typeof(l.get("good")) == TYPE_BOOL and l.has("name") and l.has("text"), true, "%s: good, name, text" % id)
		for key: String in l["mods"] as Dictionary:
			expect_equal(key in known, true, "%s: mod %s is used by the game" % [id, key])
	expect_equal(GameState.pct(10, 15), 11, "pct rounds down")
	expect_equal(GameState.pct(10, -500), 1, "pct never below 10%")

	GameState.reset()
	GameState.route_id = "yaba"
	GameState.bus = 50
	expect_equal(GameState.meter_levels().is_empty(), true, "middle meters: no levels")
	GameState.bus = 25
	expect_equal(GameState.meter_mod("wear"), 1, "worn bus wears faster")
	expect_equal(Passengers.travel_time() > float(Data.game()["travel_seconds"]), true, "worn bus: slower trips")
	GameState.bus = 90
	expect_equal(Passengers.travel_time() < float(Data.game()["travel_seconds"]), true, "good bus: faster trips")
	var ev: Events = Events.new()
	GameState.bus = 25
	expect_equal(ev.boosted_by(Data.find("events", "cards", "small_breakdown")).size(), 1, "worn bus: breakdown card says why")
	GameState.bus = 50
	expect_equal(ev.boosted_by(Data.find("events", "cards", "small_breakdown")).is_empty(), true, "bus 50: no why line")
	GameState.park = 20
	expect_equal(ev.boosted_by(Data.find("events", "cards", "park_dues")).size(), 1, "park trouble: tout card says why")

	# Goodwill 80: patience up 15%; crowd: route range + 1. Park 20: one fewer at stop 1.
	GameState.goodwill = 80
	var pax: Passengers = Passengers.new()
	EventBus.stop_started.emit(1, 4)
	pax.tick(10.0)
	var riders: Array = Data.find("routes", "routes", "yaba")["crowd"] as Array
	expect_equal(pax.crowd >= int(riders[0]) + 1 and pax.crowd <= int(riders[1]) + 1, true, "well liked: one more in the crowd")
	pax.call_fare("cheap")
	pax.tick(10.0)
	var base: float = float(Data.find("passengers", "types", str(pax.current["type"]))["patience"])
	expect_equal(float(pax.current["patience"]), float(GameState.pct(int(base * 10), GameState.mod("patience_pct") + int(Data.game()["fare_calls"]["cheap"]["patience_pct"]))) / 10.0, "well liked, cheap fare: more patience")
	expect_equal(GameState.mod("patience_pct"), 15 + 10, "Goodwill 80 and Sola both add patience")
	GameState.goodwill = 50
	EventBus.stop_started.emit(0, 4)
	pax.tick(10.0)
	expect_equal(pax.crowd >= maxi(int(riders[0]) - 1, 1) and pax.crowd <= int(riders[1]) - 1, true,
		"park trouble: one fewer in the crowd at stop 1")
	GameState.reset()


func check_save() -> void:
	for bad: String in ["", "garbage{", "[1, 2]", "{\"run\": 5}",
			"{\"run\": {\"cash\": [1], \"flags\": 7, \"ledger\": \"x\", \"stop\": {}, \"phase\": 3}}"]:
		var f: FileAccess = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
		f.store_string(bad)
		f.close()
		SaveStore.load_run()
		SaveStore.take_loaded()
	expect_equal(GameState.cash, 0, "damaged save: wrong types keep fresh values")
	expect_equal(GameState.phase, "morning", "damaged save: unknown phase falls back to Morning")
	expect_equal(DayLoop.new().resume(), "morning", "damaged save resumes at the Morning")
	GameState.from_dict({"phase": "morning", "routes_today": ["atlantis"], "fuel": 99999})
	expect_equal(GameState.fuel, int((Data.game()["fuel"] as Dictionary)["tank"]), "damaged save: fuel at most a full tank")
	DayLoop.new().resume()
	expect_equal(GameState.routes_today.size() > 0 and Data.has("routes", "routes", GameState.routes_today[0]), true,
		"damaged save: the Morning gets real routes")

	# Mid-day, a card on screen.
	var loop: DayLoop = DayLoop.new()
	var meters: Meters = Meters.new()
	var pax: Passengers = Passengers.new()
	var c: Change = Change.new()
	var ev: Events = Events.new()
	loop.start_run(false)
	Rng.seed_with(5)
	loop.choose_route("oshodi")
	for i: int in 5000:
		if not ev.current.is_empty() or GameState.ended_reason != "":
			break
		_bot_step(pax, c, ev)
	expect_equal(GameState.phase, "card", "a card is on screen")
	var saved: Dictionary = GameState.to_dict()
	var rng_state: int = Rng.state
	var card: String = GameState.card_id
	# The app is killed: systems and state are gone.
	loop = null
	meters = null
	pax = null
	c = null
	ev = null
	GameState.reset()
	Rng.seed_with(999)
	expect_equal(SaveStore.has_run(), true, "main menu sees a saved run")
	expect_equal(SaveStore.load_run(), true, "saved run loads")
	expect_equal(SaveStore.take_loaded(), true, "Route scene is told to resume")
	expect_equal(SaveStore.take_loaded(), false, "only once")
	expect_equal(GameState.to_dict(), saved, "loaded run matches the run at the card")
	expect_equal(Rng.state, rng_state, "random rolls carry on where they were")
	loop = DayLoop.new()
	meters = Meters.new()
	pax = Passengers.new()
	c = Change.new()
	ev = Events.new()
	expect_equal(loop.resume(), "card", "resumes at the card")
	ev.resume()
	expect_equal(str(ev.current.get("id", "")), card, "the same card shows again")
	var days: int = _days_ended
	_play_until_day_end(pax, c, ev, days)
	expect_equal(_days_ended, days + 1, "resumed day plays to the end")
	expect_equal(int(_ledger["earned"]) - int(_ledger["spent"]), GameState.cash - int(GameState.day_start["cash"]),
		"ledger still adds up after Continue")

	# Evening: Continue shows the same evening again.
	loop = null
	meters = null
	pax = null
	ev = null
	SaveStore.load_run()
	SaveStore.take_loaded()
	loop = DayLoop.new()
	meters = Meters.new()
	pax = Passengers.new()
	ev = Events.new()
	days = _days_ended
	expect_equal(loop.resume(), "evening", "resumes at the evening")
	expect_equal(_days_ended, days + 1, "the evening shows again")

	# Next day, first stop: Continue restarts that stop.
	loop.next_day()
	loop.choose_route("yaba")
	loop = null
	meters = null
	pax = null
	ev = null
	SaveStore.load_run()
	SaveStore.take_loaded()
	expect_equal(GameState.day, 2, "day 2 was saved")
	loop = DayLoop.new()
	meters = Meters.new()
	pax = Passengers.new()
	ev = Events.new()
	expect_equal(loop.resume(), "route", "resumes at the stop")
	days = _days_ended
	_play_until_day_end(pax, c, ev, days)
	expect_equal(_days_ended, days + 1, "resumed stop plays to the end of the day")

	# Settings outlive the run; the run is deleted when it ends.
	EventBus.settings_changed.emit("sound", false)
	expect_equal(SaveStore.get_setting("sound", true), false, "setting saved")
	expect_equal(SaveStore.has_run(), true, "saving a setting keeps the run")
	GameState.ended_reason = "broke"
	EventBus.run_ended.emit("broke")
	expect_equal(SaveStore.has_run(), false, "ended run is deleted")
	expect_equal(SaveStore.best_day() >= 2, true, "best day kept")
	EventBus.run_ended.emit("broke")
	expect_equal(SaveStore.new_best, false, "same day again is not a new best")
	expect_equal(SaveStore.get_setting("sound", true), false, "settings survive the run end")
	meters = null


# Card data rules (data/events.json): every card has a cost-0 choice; a cost-0 choice has a
# downside in every outcome (no free option); 3 outcomes per choice; a price is shown in the
# label; every base choice sets a karma flag and every flag has a follow-up; icons exist.
func check_events_data() -> void:
	var cards: Array = Data.load_file("events")["cards"] as Array
	var set_flags: Array = []
	var needed: Array = []
	var base: int = 0
	for card: Dictionary in cards:
		var id: String = str(card["id"])
		var follow_up: bool = not (card["requires_flags"] as Array).is_empty()
		needed.append_array(card["requires_flags"] as Array)
		var free: bool = false
		for ch: Dictionary in card["choices"]:
			var cost: int = int(ch["cost"])
			var upgrade: String = str(ch.get("needs_upgrade", ""))
			if upgrade != "":
				expect_equal(Data.has("upgrades", "upgrades", upgrade), true, "%s: needs a real upgrade" % id)
			free = free or (cost == 0 and upgrade == "")
			set_flags.append_array(ch.get("set_flags", []) as Array)
			if not follow_up:
				expect_equal((ch.get("set_flags", []) as Array).is_empty(), false, "%s: '%s' sets a karma flag" % [id, ch["label"]])
			if cost > 0:
				expect_equal(str(ch["label"]).contains("₦"), true, "%s: '%s' shows its price" % [id, ch["label"]])
			expect_equal((ch["outcomes"] as Array).size(), 3, "%s: '%s' has 3 outcomes" % [id, ch["label"]])
			for oc: Dictionary in ch["outcomes"]:
				var costs: bool = cost > 0 or upgrade != ""  # the upgrade is what it cost
				for v: Variant in (oc["effects"] as Dictionary).values():
					costs = costs or int(v) < 0
				expect_equal(costs, true, "%s: '%s' outcome costs something" % [id, ch["label"]])
		expect_equal(free, true, "%s: has a choice with no cash cost" % id)
		expect_equal(str(card["icon"]) in IconArt.ICONS, true, "%s: icon can be drawn" % id)
		if not follow_up:
			base += 1
	for f: Variant in set_flags:
		expect_equal(f in needed, true, "karma flag %s has a follow-up card" % f)
	for f: Variant in needed:
		expect_equal(f in set_flags, true, "follow-up flag %s is set by some choice" % f)
	expect_equal(base >= 24, true, "at least 24 base cards")


func check_event_choices() -> void:
	var ev: Events = Events.new()
	GameState.reset()
	ev.current = Data.find("events", "cards", "park_dues")
	expect_equal(ev.can_afford(0), false, "no cash: cannot pay 500")
	ev.choose(0)
	expect_equal(ev.current.is_empty(), false, "unaffordable choice does nothing")
	GameState.cash = 1000
	ev.choose(1)
	expect_equal(GameState.cash, 800, "negotiate costs 200")
	expect_equal(ev.last_result != "", true, "a rolled outcome has a result line")
	expect_equal("haggled_tout" in GameState.flags, true, "negotiate sets the karma flag")
	# The follow-up can now come up, once a run; one without its flag never does.
	var shown: Array[String] = []
	EventBus.event_card_shown.connect(func(id: String) -> void: shown.append(id))
	EventBus.run_started.emit(0, false)
	Rng.seed_with(3)
	for i: int in 60:
		EventBus.event_card_requested.emit()
		ev.current = {}
	expect_equal(shown.count("tout_returns"), 1, "follow-up card comes once a run")
	expect_equal(shown.count("officer_returns"), 0, "follow-up without its flag never comes")
	_check_repeat_rule(shown)
	# Spare tyre: its own choice on the flat-tyre card shows only while you carry one,
	# and each use takes one tyre away.
	GameState.reset()
	ev.current = Data.find("events", "cards", "tyre_puncture")
	var spare: int = (ev.current["choices"] as Array).size() - 1
	expect_equal(spare in ev.visible_choices(), false, "spare choice hidden without a spare")
	expect_equal(ev.can_afford(spare), false, "hidden choice cannot be picked")
	GameState.upgrades["spare_tyre"] = 2
	expect_equal(spare in ev.visible_choices(), true, "spare choice shows with a spare")
	ev.choose(spare)
	expect_equal(GameState.upgrade_level("spare_tyre"), 1, "one spare used")
	expect_equal(ev.last_upgrade, "spare_tyre", "result screen knows the upgrade paid off")
	ev.current = Data.find("events", "cards", "tyre_puncture")
	ev.choose(spare)
	expect_equal(GameState.upgrades.has("spare_tyre"), false, "last spare used")
	ev.current = Data.find("events", "cards", "tyre_puncture")
	expect_equal(spare in ev.visible_choices(), false, "no spares: choice gone again")
	ev.current = {}


# No base card shows again before 70% of the other base cards have shown since.
func _check_repeat_rule(shown: Array[String]) -> void:
	var base: Array[String] = []
	for c: Dictionary in Data.load_file("events")["cards"]:
		if (c["requires_flags"] as Array).is_empty():
			base.append(str(c["id"]))
	var needed: int = ceili(float(Data.game()["card_repeat_after"]) * float(base.size() - 1))
	var repeats: int = 0
	for i: int in shown.size():
		var prev: int = shown.slice(0, i).rfind(shown[i])
		if prev < 0 or not shown[i] in base:
			continue
		repeats += 1
		var others: Array[String] = []
		for j: int in range(prev + 1, i):
			if shown[j] in base and not shown[j] in others:
				others.append(shown[j])
		expect_equal(others.size() >= needed, true, "%s repeats after %d others (needs %d)" % [shown[i], others.size(), needed])
	expect_equal(repeats > 0, true, "repeat rule was exercised")


func check_shop() -> void:
	var shop: Shop = Shop.new()
	GameState.reset()
	GameState.cash = 1000
	expect_equal(shop.buy("seat_covers"), false, "cannot buy without the cash")
	GameState.cash = 5000
	expect_equal(shop.buy("seat_covers"), true, "buy seat covers")
	expect_equal(GameState.cash, 2500, "price paid")
	expect_equal(GameState.upgrade_level("seat_covers"), 1, "level 1")
	expect_equal(shop.can_buy("seat_covers"), false, "level 2 costs more than the cash left")
	GameState.apply({"goodwill": 2})
	expect_equal(GameState.goodwill, 53, "seat covers add 1 to goodwill gains")
	GameState.apply({"goodwill": -2})
	expect_equal(GameState.goodwill, 51, "seat covers do not change losses")
	GameState.cash = 20000
	expect_equal(shop.buy("seat_covers") and shop.buy("seat_covers"), true, "buy levels 2 and 3")
	expect_equal(GameState.cash, 10000, "level prices paid")
	expect_equal(shop.buy("seat_covers"), false, "no level 4")
	GameState.goodwill = 50
	GameState.apply({"goodwill": 2})
	expect_equal(GameState.goodwill, 55, "level 3 adds 3 to goodwill gains")
	# Paint: one at a time, its mods count.
	expect_equal(shop.paint("mafo"), true, "paint the bus")
	expect_equal(GameState.mod("extra_riders"), 1, "Mafo paint adds a rider")
	expect_equal(shop.paint("mafo"), false, "same paint twice does nothing")
	shop.paint("no_shaking")
	expect_equal(GameState.mod("extra_riders"), 0, "repaint replaces the old paint")
	# Cash box level 1 cuts the overpaid loss by 40%: paid 200, fare 150, gave 100 = 50 over, lose 30.
	GameState.reset()
	GameState.upgrades["cash_box"] = 1
	var c: Change = Change.new()
	EventBus.passenger_arrived.emit({"id": "cb", "paid": 200, "fare": 150, "fake": false})
	c.add_note(100)
	expect_equal(GameState.cash, 120, "cash box cuts wrong-change loss")


# Crew: the bus and driver change the start and the whole week; reputation unlocks more.
func check_crew() -> void:
	var loop: DayLoop = DayLoop.new()
	var start: Dictionary = Data.game()["start"] as Dictionary
	loop.start_run(false, "rickety", "bisi")
	expect_equal(GameState.bus, int(start["bus"]) - 25, "Rickety Rocket starts worn")
	expect_equal(GameState.cash, int(start["cash"]) + 1500, "Rickety Rocket extra cash")
	expect_equal(GameState.park, int(start["park"]) + 15, "Aunty Bisi park friends")
	expect_equal(GameState.mod("wear"), 1, "Rickety Rocket wears fast")
	expect_equal(GameState.mod("card_weight_tout") <= -60, true, "Aunty Bisi: fewer touts")
	loop.start_run(false, "nope", "nope")
	expect_equal(GameState.bus_type + "/" + GameState.driver, "classic/sola", "unknown crew falls back")
	for b: Dictionary in Data.load_file("crew")["buses"] + Data.load_file("crew")["drivers"]:
		loop.start_run(false, str(b["id"]), str(b["id"]))
		expect_equal(GameState.bus > 0 and GameState.park > 0 and GameState.park < 100, true, "%s: safe start" % b["id"])
	# Reputation: day x per_day at run end, spent to unlock.
	var rep: int = SaveStore.reputation()
	GameState.day = 4
	GameState.ended_reason = "broke"
	EventBus.run_ended.emit("broke")
	var per_day: int = int((Data.game()["reputation"] as Dictionary)["per_day"])
	expect_equal(SaveStore.rep_earned, 4 * per_day, "reputation earned per day survived")
	expect_equal(SaveStore.reputation(), rep + 4 * per_day, "reputation kept")
	var cost: int = SaveStore.reputation() + 1
	expect_equal(SaveStore.unlock("test_bus", cost), false, "cannot unlock without the reputation")
	expect_equal(SaveStore.unlock("test_bus", SaveStore.reputation()), true, "unlock")
	expect_equal(SaveStore.is_unlocked("test_bus", 99), true, "stays unlocked")
	expect_equal(SaveStore.reputation(), 0, "reputation spent")
	expect_equal(SaveStore.is_unlocked("classic", 0), true, "open from the start")
	GameState.reset()


# The manager's jobs: fare call and seats, squeezing in, exact payers, fuel, the owner.
func check_management() -> void:
	var loop: DayLoop = DayLoop.new()
	var meters: Meters = Meters.new()
	var pax: Passengers = Passengers.new()
	var c: Change = Change.new()
	loop.start_run(false)
	Rng.seed_with(3)
	GameState.fuel_price = 30
	var cash: int = GameState.cash
	loop.choose_route("yaba", 100)
	expect_equal(GameState.cash, cash - 50 * 30, "fill up at today's price")
	expect_equal(GameState.fuel, 100 - DayLoop.fuel_need("yaba"), "the drive to the first stop burns fuel")
	pax.tick(10.0)
	expect_equal(pax.awaiting_call, true, "at the stop, the crowd waits for the fare call")
	var cheap: int = int(pax.preview("cheap")["board"])
	var high: int = int(pax.preview("high")["board"])
	expect_equal(cheap >= high, true, "cheap fare: at least as many board as high")
	expect_equal(int(pax.preview("high")["fare"]) > int(pax.preview("cheap")["fare"]), true, "high fare costs more")
	pax.tick(10.0)
	expect_equal(pax.current.is_empty(), true, "nobody boards before the call")
	# A full bus: only the free seats board; squeezing packs more in and wears the bus.
	for i: int in GameState.seats() - 1:
		GameState.onboard.append(9)
	expect_equal(int(pax.preview("cheap")["board"]), 1, "one free seat: one boards")
	var extra: int = int(pax.preview("cheap")["extra"])
	var bus: int = GameState.bus
	pax.call_fare("cheap", true)
	expect_equal(pax.waiting(), 1 + extra, "squeezed riders join the queue")
	expect_equal(GameState.bus, bus - extra * int(Data.game()["squeeze"]["bus_per_extra"]), "squeezing wears the bus")
	expect_equal(GameState.mod("card_weight_officer") > 0 or extra == 0, true, "squeezing draws officers")
	# Exact payer: only Collect ends it.
	EventBus.passenger_arrived.emit({"id": "x", "exact": true, "paid": 200, "fare": 200, "fake": false, "discount": 0})
	expect_equal(c.done, false, "exact payer waits for Collect")
	cash = GameState.cash
	c.collect()
	expect_equal(GameState.cash, cash + 200, "Collect takes the fare")
	# Empty tank: the roadside seller fills it for every leg left today plus a spare, at the
	# mark-up, so the tank counts down and still holds the spare at the last stop (bug 0.1).
	GameState.fuel = 0
	GameState.card_after = []
	var need: int = DayLoop.fuel_need("yaba")
	var mult: int = int(Data.game()["fuel"]["roadside_mult"])
	var stops: int = (Data.find("routes", "routes", "yaba")["stops"] as Array).size()
	var legs_left: int = stops - 1
	var spare: int = int(Data.game()["fuel"]["roadside_spare"])
	var bought: int = need * legs_left + spare
	EventBus.stop_cleared.emit(0)
	expect_equal(GameState.fuel, need * (legs_left - 1) + spare, "roadside fuel: tank holds the legs still to drive and a spare")
	expect_equal(int(GameState.ledger.get("roadside_fuel", 0)), -bought * 30 * mult, "roadside fuel: bought at the mark-up")
	for i: int in range(1, stops - 1):
		EventBus.stop_cleared.emit(i)
	expect_equal(GameState.fuel, spare, "roadside fuel: never 0 after buying, the spare is left")
	expect_equal(int(GameState.ledger.get("roadside_fuel", 0)), -bought * 30 * mult, "roadside fuel: bought once")
	# Fuel cards put fuel in the tank (never past it), and the fuel queue only shows when low.
	GameState.fuel = 12
	GameState.apply({"fuel": 30})
	expect_equal(GameState.fuel, 42, "fuel card: +30 fuel")
	GameState.apply({"fuel": 500})
	expect_equal(GameState.fuel, int(Data.game()["fuel"]["tank"]), "fuel card: never past a full tank")
	var queue: Dictionary = Data.find("events", "cards", "fuel_queue")
	for ch: Dictionary in queue["choices"]:
		for oc: Dictionary in ch["outcomes"]:
			expect_equal(int((oc["effects"] as Dictionary).get("fuel", 0)) > 0, true, "fuel queue: '%s' fills the tank" % ch["label"])
	var ev: Events = Events.new()
	GameState.fuel = int(queue["max_fuel"]) + 1
	expect_equal(ev._eligible(queue, 24), false, "fuel queue: not with fuel in the tank")
	GameState.fuel = int(queue["max_fuel"])
	expect_equal(ev._eligible(queue, 24), true, "fuel queue: shows when the tank is low")
	# The owner: three missed deliveries and he takes the bus.
	GameState.reset()
	loop.start_run(false)
	GameState.owner_strikes = 2
	GameState.cash = 0
	loop.choose_route("yaba", 0)
	GameState.cash = -500
	EventBus.stop_cleared.emit(3)
	expect_equal(GameState.ended_reason, "owner_took_bus", "third missed delivery: the owner takes his bus")
	meters = null
	GameState.reset()


# Bug 0.5: after Ui.touch_scroll, buttons in the list (also ones added later) pass touches
# on to the ScrollContainer; sliders keep theirs.
func check_touch_scroll() -> void:
	var scroll: ScrollContainer = ScrollContainer.new()
	add_child(scroll)
	var box: VBoxContainer = VBoxContainer.new()
	scroll.add_child(box)
	var early: Button = Button.new()
	box.add_child(early)
	Ui.touch_scroll(scroll)
	var panel: PanelContainer = PanelContainer.new()
	var late: Button = Button.new()
	panel.add_child(late)
	box.add_child(panel)
	var slider: HSlider = HSlider.new()
	box.add_child(slider)
	expect_equal(early.mouse_filter, Control.MOUSE_FILTER_PASS, "touch scroll: button passes touches")
	expect_equal(late.mouse_filter, Control.MOUSE_FILTER_PASS, "touch scroll: button added later passes touches")
	expect_equal(slider.mouse_filter, Control.MOUSE_FILTER_STOP, "touch scroll: slider keeps its drag")
	expect_equal(scroll.scroll_deadzone > 0, true, "touch scroll: a dead zone keeps taps taps")
	scroll.free()


# NEXT.md 0.7: the morning repair and the shop's full service raise Bus, once a day each,
# never past 100, never with too little cash; a new morning allows them again.
func check_repairs() -> void:
	var loop: DayLoop = DayLoop.new()
	var shop: Shop = Shop.new()
	loop.start_run(false)
	var repair: Dictionary = Data.game()["repair"] as Dictionary
	var service: Dictionary = Data.game()["service"] as Dictionary
	GameState.bus = 50
	GameState.cash = 10000
	expect_equal(loop.repair(), true, "repair: works in the morning")
	expect_equal(GameState.bus, 50 + int(repair["bus"]), "repair: Bus up")
	expect_equal(GameState.cash, 10000 - int(repair["price"]), "repair: costs its price")
	expect_equal(loop.repair(), false, "repair: once a day")
	var bus: int = GameState.bus
	expect_equal(shop.service(), true, "service: works")
	expect_equal(GameState.bus, bus + int(service["bus"]), "service: Bus up")
	expect_equal(shop.service(), false, "service: once a day")
	loop.next_day()
	GameState.bus = 99
	expect_equal(loop.repair(), true, "repair: allowed again the next morning")
	expect_equal(GameState.bus, 100, "repair: never past 100")
	loop.next_day()
	expect_equal(shop.can_service(), false, "service: not at Bus 100")
	GameState.bus = 50
	GameState.cash = int(repair["price"]) - 1
	expect_equal(DayLoop.can_repair(), false, "repair: not without the cash")
	GameState.cash = 10000
	GameState.phase = "route"
	expect_equal(DayLoop.can_repair(), false, "repair: only in the morning")
	GameState.reset()


# Pause stops the whole game and Resume starts it again; the sound setting mutes and
# unmutes; the run end screen builds for every ending without errors.
func check_pause_and_run_end() -> void:
	var pause: PauseScreen = PauseScreen.new()
	add_child(pause)
	pause.open()
	expect_equal(get_tree().paused, true, "pause: the game stops")
	pause.close()
	expect_equal(get_tree().paused, false, "pause: Resume starts it again")
	pause.free()
	EventBus.settings_changed.emit("sound", false)
	expect_equal(AudioBus.muted, true, "sound off mutes")
	EventBus.settings_changed.emit("sound", true)
	expect_equal(AudioBus.muted, false, "sound on unmutes")
	EventBus.settings_changed.emit("high_contrast", true)
	expect_equal(Contrast.visible, true, "high contrast on: the filter shows")
	expect_equal(bool(SaveStore.get_setting("high_contrast", false)), true, "high contrast is saved")
	EventBus.settings_changed.emit("high_contrast", false)
	expect_equal(Contrast.visible, false, "high contrast off")
	var end: RunEndScreen = RunEndScreen.new()
	add_child(end)
	for reason: String in RunEndScreen.REASONS:
		end.show_result(reason)
		expect_equal(end.visible, true, "run end shows for " + reason)
		expect_equal(str(RunEndScreen.REASONS[reason][0]) in IconArt.ICONS, true, "run end icon exists: " + reason)
	end.free()


# Weather, the daily route, route-only cards and the pause button after a run.
func check_polish() -> void:
	var loop: DayLoop = DayLoop.new()
	var pax: Passengers = Passengers.new()
	# Weather: every morning picks a known condition; its mods last the day.
	loop.start_run(false)
	expect_equal(Data.has("game", "weather", GameState.weather), true, "weather: a known condition")
	loop.choose_route("yaba")
	GameState.day_mods = {}
	var plain: int = int(pax.preview("normal")["fare"])
	GameState.day_mods = {"fare_pct": 20}
	expect_equal(int(pax.preview("normal")["fare"]) > plain, true, "weather: rain fares are higher")
	# Daily route: the same day for everyone, and the best result is kept.
	loop.start_run(true)
	var first: Array = [GameState.routes_today.duplicate(), GameState.weather, GameState.fuel_price]
	loop.start_run(true)
	expect_equal([GameState.routes_today, GameState.weather, GameState.fuel_price], first, "daily: same routes, weather and fuel price")
	GameState.day = 4
	GameState.cash = 900
	SaveStore._on_run_ended("broke")
	expect_equal(SaveStore.daily_best().get("day"), 4, "daily: best day kept")
	GameState.day = 2
	SaveStore._on_run_ended("broke")
	expect_equal(SaveStore.daily_best().get("day"), 4, "daily: a worse replay does not replace the best")
	var end: RunEndScreen = RunEndScreen.new()
	add_child(end)
	expect_equal(end.share_text().contains("survived 2 of"), true, "daily: share text says how far you got")
	end.free()
	expect_equal(SaveStore.take_daily(), false, "daily: nothing requested")
	SaveStore.request_daily()
	expect_equal(SaveStore.take_daily(), true, "daily: requested once")
	expect_equal(SaveStore.take_daily(), false, "daily: taken only once")
	# Music cards name a sound AudioBus has, and each has a "louder" choice that turns it up.
	var music: int = 0
	for c: Dictionary in Data.load_file("events")["cards"]:
		if c.has("music"):
			music += 1
			expect_equal(AudioBus.SOUNDS.has(str(c["music"])), true, "card music exists: " + str(c["id"]))
			var louder: int = 0
			for ch: Dictionary in c["choices"]:
				louder += 1 if bool(ch.get("louder", false)) else 0
			expect_equal(louder, 1, "music card has one louder choice: " + str(c["id"]))
	expect_equal(music >= 3, true, "three music cards")
	# Outcomes that kill the song: only on music cards, and only "blow" or "stop".
	var stops: int = 0
	for c: Dictionary in Data.load_file("events")["cards"]:
		for ch: Dictionary in c["choices"]:
			for oc: Dictionary in ch["outcomes"]:
				if oc.has("music"):
					stops += 1
					expect_equal(str(oc["music"]) in ["blow", "stop"] and c.has("music"), true, "music outcome: " + str(oc["result"]))
	expect_equal(stops >= 5, true, "the blown speaker and the calm bus stop the music")
	expect_equal(AudioBus.SOUNDS.has("win"), true, "a win has its own sound")
	AudioBus.stop_clip()  # Continue with no clip playing: nothing happens, no error
	for path: Variant in AudioBus.SOUNDS.values() + AudioBus.LOOPS.values():
		expect_equal(ResourceLoader.exists(str(path)), true, "sound file exists: " + str(path))
	# Route-only cards show only on their route.
	var ev: Events = Events.new()
	var card: Dictionary = Data.find("events", "cards", "obalende_checkpoint")
	GameState.route_id = "yaba"
	expect_equal(ev._eligible(card, 24), false, "route card: not on another route")
	GameState.route_id = "obalende"
	expect_equal(ev._eligible(card, 24), true, "route card: on its route")
	# Pause button: hidden once the run is over.
	var hud: Hud = Hud.new()
	add_child(hud)
	GameState.ended_reason = "broke"
	hud.refresh()
	expect_equal((hud.get("_pause") as Button).disabled, true, "pause button hidden after the run")
	GameState.ended_reason = ""
	for phase: String in ["morning", "evening"]:
		GameState.phase = phase
		hud.refresh()
		expect_equal((hud.get("_pause") as Button).disabled, true, "no pause button between days: " + phase)
	GameState.phase = "route"
	hud.refresh()
	expect_equal((hud.get("_pause") as Button).disabled, false, "pause button on the road")
	hud.free()
	GameState.reset()


# Tips and the guide: every tip the game asks for exists, no {placeholder} is left
# unfilled, and a seen tip stays seen until "Show tips again".
func check_tips() -> void:
	var ids: Array[String] = ["crew", "morning", "shop", "fare_call", "squeeze", "change", "exact", "student",
		"fake", "card", "upgrade_option", "evening", "strike", "danger", "drop_goodwill", "drop_bus", "drop_park"]
	for id: String in ids:
		expect_equal(Data.has("tips", "tips", id), true, "tip exists: " + id)
	var all: Array = (Data.load_file("tips")["tips"] as Array) + (Data.load_file("tips")["guide"] as Array)
	for t: Dictionary in all:
		expect_equal(Tips.fill(str(t["text"])).contains("{"), false, "placeholders filled: " + str(t["title"]))
		expect_equal(Tips.fill(str(t["text"])).contains(".0 "), false, "whole numbers, not 7.0: " + str(t["title"]))
	SaveStore.reset_tips()
	expect_equal(SaveStore.tip_seen("crew"), false, "tips reset")
	SaveStore.mark_tip("crew")
	expect_equal(SaveStore.tip_seen("crew"), true, "a seen tip stays seen")
	SaveStore.reset_tips()
	expect_equal(Ui.naira(1550), "₦1,550", "naira with commas")
	expect_equal(Ui.naira(-1234567), "−₦1,234,567", "negative naira")
	expect_equal(Ui.naira(500), "₦500", "short naira")


func check_rules_examples() -> void:
	var c: Change = Change.new()
	for i: int in RULES_EXAMPLES.size():
		var ex: Array = RULES_EXAMPLES[i] as Array
		GameState.reset()
		_result = ""
		EventBus.passenger_arrived.emit({"id": str(i), "paid": ex[0], "fare": ex[1], "fake": ex[2]})
		for tap: Variant in ex[3] as Array:
			if tap is String and tap == "R":
				c.reject_note()
			elif tap is String and tap == "W":
				_result = "walked_off"
				EventBus.passenger_left.emit(str(i))
			elif int(tap) > 0:
				c.add_note(int(tap))
			else:
				c.remove_note(-int(tap))
		expect_equal(_result, ex[4], "RULES example %d result" % (i + 1))
		expect_equal(GameState.cash, ex[5], "RULES example %d cash" % (i + 1))


func check_harness() -> void:
	expect_equal(1 + 1, 2, "harness sanity")


func expect_equal(actual: Variant, expected: Variant, label: String) -> void:
	_checks += 1
	if actual != expected:
		_failures += 1
		printerr("SCRIPT ERROR: test failed: ", label, " expected ", expected, " got ", actual)
