# Edge-case runner: drives the real systems (and the Route scene at the end) through hundreds
# of edge cases and checks, for each one: no engine or script error, no soft-lock, the ledger
# adds up, meters stay in 0..100, the tank never goes below 0, the run ends at most once.
#   "$GODOT" --headless --path . res://tools/edge_cases.tscn
#   "$GODOT" --headless --path . res://tools/edge_cases.tscn -- --only=fuel   (one group)
#   "$GODOT" --headless --path . res://tools/edge_cases.tscn -- --verbose     (every case)
# Prints one line per failed case and a summary; exits 1 if any case failed.
extends Node

const DT: float = 0.1
const SAVE: String = "user://edge_cases_save.json"
const REASONS: Array[String] = ["week_complete", "broke", "owner_took_bus", "no_goodwill", "bus_dead",
	"park_locked_out", "park_takeover"]
const END_AT_ZERO: Dictionary = {"bus": "bus_dead", "goodwill": "no_goodwill", "park": "park_locked_out"}


# Counts engine errors (push_error, SCRIPT ERROR, null calls) so each case can see its own.
class ErrorLog extends Logger:
	var count: int = 0
	var first: String = ""

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		count += 1
		if first == "":
			first = "%s (%s:%d %s)" % [rationale if rationale != "" else code, file.get_file(), line, function]

	func _log_message(_message: String, _error: bool) -> void:
		pass


var _log: ErrorLog = ErrorLog.new()
var _loop: DayLoop
var _meters: Meters
var _pax: Passengers
var _change: Change
var _events: Events
var _shop: Shop

var _verbose: bool = false
var _only: String = ""
var _total: int = 0
var _failed: Array[String] = []
var _group_counts: Dictionary = {}
var _group: String = ""
var _case: String = ""
var _fails: Array[String] = []
var _err0: int = 0

# Signal counters, reset per case
var _run_ends: int = 0
var _days_ended: int = 0
var _stops: int = 0
var _arrivals: int = 0
var _fuel_outs: int = 0
var _fuel_cost: int = 0
var _danger: Array[String] = []
var _choice_fx: Dictionary = {}
var _check_ledger: bool = true
var _min_fuel: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # keeps running while the pause menu pauses the tree
	OS.add_logger(_log)
	for a: String in OS.get_cmdline_user_args():
		if a == "--verbose":
			_verbose = true
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	SaveStore.path = SAVE  # never touch the real save
	SaveStore.autosave = false
	_connect()
	_systems()
	await _run()
	DirAccess.remove_absolute(SAVE)
	print("edge cases: %d cases, %d failed" % [_total, _failed.size()])
	var groups: Array[String] = []
	for g: String in _group_counts:
		groups.append("%s %d" % [g, int(_group_counts[g])])
	print("  by group: ", ", ".join(groups))
	OS.remove_logger(_log)
	# Not get_tree(): if a case ever changes the scene, this node is gone and the run would hang.
	(Engine.get_main_loop() as SceneTree).quit(1 if _failed.size() > 0 else 0)


func _run() -> void:
	if _on("meters"):
		cases_meters()
	if _on("endings"):
		cases_day_end_rules()
		cases_endings_mid_day()
		cases_endings_at_day_end()
		cases_two_at_once()
	if _on("fuel"):
		cases_fuel()
	if _on("cards"):
		cases_cards()
		cases_cards_never_stuck()
		cases_card_eligibility()
	if _on("shop"):
		cases_shop()
	if _on("crew"):
		cases_crew()
	if _on("weather"):
		cases_weather_grid()
	if _on("saves"):
		cases_continue()
		cases_damaged_saves()
	if _on("daily"):
		cases_daily()
	if _on("weeks"):
		cases_weeks()
	if _on("screens"):
		await cases_screens()


func _on(group: String) -> bool:
	_group = group
	return _only == "" or _only == group


# --- harness ---------------------------------------------------------------------------------

func _connect() -> void:
	EventBus.run_ended.connect(func(_r: String) -> void: _run_ends += 1)
	EventBus.day_ended.connect(_on_day_ended)
	EventBus.stop_started.connect(func(_i: int, _n: int) -> void:
		_stops += 1
		_min_fuel = mini(_min_fuel, GameState.fuel)
		_invariants("stop_started"))
	EventBus.passenger_arrived.connect(_on_arrived)
	EventBus.fuel_ran_out.connect(func(cost: int) -> void:
		_fuel_outs += 1
		_fuel_cost += cost)
	EventBus.meter_in_danger.connect(func(m: String) -> void: _danger.append(m))
	EventBus.event_choice_made.connect(func(_id: String, _i: int, fx: Dictionary) -> void: _choice_fx = fx)


func _systems() -> void:
	_loop = DayLoop.new()
	_meters = Meters.new()
	_pax = Passengers.new()
	_change = Change.new()
	_events = Events.new()
	_shop = Shop.new()


func _drop_systems() -> void:
	_loop = null
	_meters = null
	_pax = null
	_change = null
	_events = null
	_shop = null


func _begin(name: String) -> void:
	_case = name
	_fails = []
	_err0 = _log.count
	_log.first = ""
	_run_ends = 0
	_days_ended = 0
	_stops = 0
	_arrivals = 0
	_fuel_outs = 0
	_fuel_cost = 0
	_danger = []
	_choice_fx = {}
	_check_ledger = true
	_min_fuel = 1 << 30
	if _events != null:
		_events.current = {}


func _end() -> void:
	if _log.count > _err0:
		_fails.append("%d engine error(s), first: %s" % [_log.count - _err0, _log.first])
	if _run_ends > 1:
		_fails.append("run_ended fired %d times" % _run_ends)
	_total += 1
	_group_counts[_group] = int(_group_counts.get(_group, 0)) + 1
	if not _fails.is_empty():
		var line: String = "FAIL [%s] %s: %s" % [_group, _case, "; ".join(_fails)]
		_failed.append(line)
		print(line)
	elif _verbose:
		print("ok   [%s] %s" % [_group, _case])


func _expect(cond: bool, msg: String) -> void:
	if not cond and not msg in _fails:
		_fails.append(msg)


func _invariants(where: String) -> void:
	if _case == "":
		return
	for m: String in GameState.METERS:
		var v: int = int(GameState.get(m))
		_expect(v >= GameState.METER_MIN and v <= GameState.METER_MAX, "%s out of range (%d) at %s" % [m, v, where])
	var tank: int = int((Data.game()["fuel"] as Dictionary)["tank"])
	_expect(GameState.fuel >= 0 and GameState.fuel <= tank, "fuel %d outside 0..%d at %s" % [GameState.fuel, tank, where])
	_expect(GameState.ended_reason == "" or GameState.ended_reason in REASONS, "unknown end reason " + GameState.ended_reason)
	_expect(GameState.phase in ["morning", "route", "card", "evening"], "bad phase " + GameState.phase)


func _on_day_ended(ledger: Dictionary) -> void:
	_days_ended += 1
	_invariants("day_ended")
	if _case == "" or not _check_ledger or GameState.day_start.is_empty():
		return
	var change: int = GameState.cash - int(GameState.day_start.get("cash", GameState.cash))
	_expect(int(ledger["earned"]) - int(ledger["spent"]) == change,
		"ledger %d - %d does not match the cash change %d" % [int(ledger["earned"]), int(ledger["spent"]), change])


@warning_ignore("integer_division")
func _on_arrived(p: Dictionary) -> void:
	_arrivals += 1
	if _case == "":
		return
	var step: int = int(Data.game()["fare_step"])
	var fare: int = int(p["fare"])
	_expect(fare >= step and fare % step == 0, "fare %d is not a positive multiple of %d" % [fare, step])
	_expect(int(p["paid"]) >= fare, "paid %d is less than the fare %d" % [int(p["paid"]), fare])
	_expect(float(p["patience"]) > 0.0, "patience is %s" % p["patience"])
	_expect((int(p["paid"]) - fare) % step == 0, "change due %d cannot be made with notes" % (int(p["paid"]) - fare))


# The fast perfect bot (as in tests/run_tests.gd), with a fare call and squeeze.
func _bot_step(call: String = "normal", squeeze: bool = false) -> void:
	var notes: Array = Data.game()["notes"] as Array
	if not _events.current.is_empty():
		var pick: int = -1
		for i: int in _events.visible_choices():
			if _events.can_afford(i):
				pick = i
				break
		if pick < 0:
			_expect(false, "card %s: no affordable choice (soft-lock)" % GameState.card_id)
			_events.current = {}
			return
		_events.choose(pick)
	elif _pax.awaiting_call:
		_pax.call_fare(call, squeeze)
	elif not _pax.current.is_empty() and not _change.done:
		if bool(_pax.current.get("exact", false)):
			_change.collect()
		elif bool(_pax.current["fake"]):
			_change.reject_note()
		elif int(_pax.current["discount"]) > 0 and not bool(_pax.current["decided"]):
			_pax.refuse_discount()
		else:
			for j: int in range(notes.size() - 1, -1, -1):
				if int(notes[j]) <= _change.due - _change.total():
					_change.add_note(int(notes[j]))
					break
	_pax.tick(DT)


# Plays until the day ends or the run ends. Returns "day", "end" or "softlock".
func _play_day(call: String = "normal", squeeze: bool = false) -> String:
	var before: int = _days_ended
	for i: int in 20000:
		if _days_ended > before:
			return "day"
		if GameState.ended_reason != "":
			return "end"
		_bot_step(call, squeeze)
	_expect(false, "soft-lock: the day never ended (phase %s, stop %d)" % [GameState.phase, GameState.stop])
	return "softlock"


# Steps the bot until cond is true (checked before each step). False if the day ended first.
func _play_until(cond: Callable) -> bool:
	var before: int = _days_ended
	for i: int in 20000:
		if bool(cond.call()):
			return true
		if _days_ended > before or GameState.ended_reason != "":
			return false
		_bot_step()
	return false


func _new_run(bus_type: String = "classic", driver: String = "sola") -> void:
	_loop.start_run(false, bus_type, driver)
	_events.current = {}


func _stops_of(route: String) -> int:
	return (Data.find("routes", "routes", route)["stops"] as Array).size()


func _route_ids() -> Array[String]:
	var out: Array[String] = []
	for r: Dictionary in Data.load_file("routes")["routes"]:
		out.append(str(r["id"]))
	return out


# --- 1. meters at the edges ------------------------------------------------------------------

func cases_meters() -> void:
	for m: String in GameState.METERS:
		for v: int in [0, 1, 20, 21, 99, 100]:
			for delta: int in [-1, 0, 1]:
				_begin("%s at %d, change %+d" % [m, v, delta])
				_new_run()
				GameState.set(m, v)
				GameState.apply({m: delta})
				var now: int = clampi(v + delta, 0, 100)
				var want: String = ""
				if now <= 0:
					want = str(END_AT_ZERO[m])
				elif m == "park" and now >= 100:
					want = "park_takeover"
				_expect(int(GameState.get(m)) == now, "%s is %d, expected %d" % [m, int(GameState.get(m)), now])
				_expect(GameState.ended_reason == want, "ended '%s', expected '%s'" % [GameState.ended_reason, want])
				if want == "" and now <= int(Data.game()["danger_at"]):
					_expect(m in _danger, "no danger warning at %d" % now)
				_end()


# --- 2. endings ------------------------------------------------------------------------------

# Meters' end-of-day rules on their own: owner strikes, then debt, then the week.
func cases_day_end_rules() -> void:
	var limit: int = int(Data.game()["debt_limit"])
	var strikes_max: int = int(Data.game()["owner_strikes"])
	for cash: int in [-limit - 1, -limit, -limit + 1, 0, 100000]:
		for strikes: int in [0, strikes_max - 1, strikes_max]:
			for day: int in [1, 6, 7]:
				_begin("day end: cash %d, strikes %d, day %d" % [cash, strikes, day])
				_new_run()
				_check_ledger = false
				GameState.cash = cash
				GameState.owner_strikes = strikes
				GameState.day = day
				EventBus.day_ended.emit({"earned": 0, "spent": 0, "lines": []})
				var want: String = ""
				if strikes >= strikes_max:
					want = "owner_took_bus"
				elif cash < -limit:
					want = "broke"
				elif day >= int(Data.game()["days_in_week"]):
					want = "week_complete"
				_expect(GameState.ended_reason == want, "ended '%s', expected '%s'" % [GameState.ended_reason, want])
				_end()
	var owed: int = int(Data.find("crew", "buses", "classic")["delivery"])
	for cash: int in [owed - 1, owed, owed + 1, -100]:
		_begin("owner's delivery with cash %d" % cash)
		_new_run()
		GameState.cash = cash
		_loop._pay_owner()
		var paid: bool = cash >= owed
		_expect(GameState.delivery_paid == paid, "delivery_paid %s" % GameState.delivery_paid)
		_expect(GameState.owner_strikes == (0 if paid else 1), "strikes %d" % GameState.owner_strikes)
		_expect(GameState.cash == (cash - owed if paid else cash), "cash %d after delivery" % GameState.cash)
		_end()


# A meter ending on every day, while the bus waits for the fare call, mid-change, or on a card.
func cases_endings_mid_day() -> void:
	var how: Dictionary = {"no_goodwill": {"goodwill": -100}, "bus_dead": {"bus": -100},
		"park_locked_out": {"park": -100}, "park_takeover": {"park": 100}}
	var moments: Dictionary = {
		"fare call": func() -> bool: return _pax.awaiting_call,
		"giving change": func() -> bool: return not _pax.current.is_empty() and not _change.done,
		"event card": func() -> bool: return not _events.current.is_empty(),
	}
	for reason: String in how:
		for day: int in range(1, 8):
			for moment: String in moments:
				_begin("%s on day %d at the %s" % [reason, day, moment])
				_new_run()
				GameState.day = day
				_loop.choose_route("ikorodu")  # 6 stops: room for cards
				if not _play_until(moments[moment] as Callable):
					_expect(false, "never reached the %s" % moment)
					_end()
					continue
				GameState.apply(how[reason] as Dictionary)
				_expect(GameState.ended_reason == reason, "ended '%s'" % GameState.ended_reason)
				_after_end_checks()
				_end()


# After the run ends nothing more happens: no stops, passengers, days; nothing to buy.
func _after_end_checks() -> void:
	var stops: int = _stops
	var arrivals: int = _arrivals
	var days: int = _days_ended
	var day: int = GameState.day
	for i: int in 300:
		_bot_step()
	_expect(_stops == stops, "a stop started after the run ended")
	_expect(_arrivals == arrivals, "a passenger arrived after the run ended")
	_expect(_days_ended == days, "a day ended after the run ended")
	_loop.next_day()
	_expect(GameState.day == day, "next_day worked after the run ended")
	var route: String = GameState.route_id
	_loop.choose_route("yaba")
	_expect(GameState.route_id == route, "choose_route worked after the run ended")
	_expect(not _shop.can_buy("seat_covers") and not _shop.can_service() and not DayLoop.can_repair(),
		"shop or repair open after the run ended")


# Broke and the owner at the end of a real day, on every day; and surviving it.
func cases_endings_at_day_end() -> void:
	for day: int in range(1, 8):
		for kind: String in ["broke", "owner_took_bus", "survive"]:
			_begin("%s at the end of day %d" % [kind, day])
			_new_run()
			GameState.day = day
			_loop.choose_route("yaba")
			if kind == "broke":
				GameState.cash = -20000
			elif kind == "owner_took_bus":
				GameState.owner_strikes = int(Data.game()["owner_strikes"]) - 1
				GameState.cash = -4500  # a day's fares cannot cover the delivery from here
			else:
				GameState.cash = 100000
			_check_ledger = false  # cash was set by hand mid-day
			var r: String = _play_day()
			var want: String = kind
			if kind == "survive":
				want = "week_complete" if day >= int(Data.game()["days_in_week"]) else ""
			_expect(r != "softlock", "soft-lock")
			_expect(GameState.ended_reason == want, "ended '%s', expected '%s'" % [GameState.ended_reason, want])
			_end()


# Two meters hit their limit in the same change: the run ends once, with one of them.
func cases_two_at_once() -> void:
	var combos: Array = [
		[{"bus": -100, "goodwill": -100}, ["bus_dead", "no_goodwill"]],
		[{"goodwill": -100, "bus": -100}, ["bus_dead", "no_goodwill"]],
		[{"park": -100, "goodwill": -100}, ["park_locked_out", "no_goodwill"]],
		[{"bus": -100, "park": 100}, ["bus_dead", "park_takeover"]],
		[{"park": 100, "goodwill": -100}, ["park_takeover", "no_goodwill"]],
		[{"cash": -99999, "bus": -100}, ["bus_dead"]],
	]
	for c: Array in combos:
		_begin("two endings at once: %s" % str(c[0]))
		_new_run()
		_loop.choose_route("yaba")
		GameState.apply(c[0] as Dictionary)
		_expect(GameState.ended_reason in (c[1] as Array), "ended '%s'" % GameState.ended_reason)
		_expect(_run_ends == 1, "run_ended fired %d times" % _run_ends)
		_end()


# --- 3. fuel ---------------------------------------------------------------------------------

# The tank runs dry before each leg in turn (and starts at 0), with cash, without, and in debt.
func cases_fuel() -> void:
	for route: String in _route_ids():
		var n: int = _stops_of(route)
		for leg: int in range(-1, n):
			for cash: int in [2000, 0, -4900]:
				_begin("%s: tank dry %s, cash %d" % [route, "from the start (0)" if leg < 0 else "on leg %d" % leg, cash])
				_new_run()
				var need: int = DayLoop.fuel_need(route)
				GameState.cash = cash
				GameState.fuel = 0 if leg < 0 else need * leg + need - 1
				_loop.choose_route(route, 0)
				GameState.card_after = []  # cards can add fuel; keep this about the tank
				var r: String = _play_day()
				_expect(r != "softlock", "soft-lock")
				_expect(_fuel_outs == 1, "ran out %d times, expected once" % _fuel_outs)
				_expect(_min_fuel >= 0, "tank went below 0 (%d)" % _min_fuel)
				_expect(int(GameState.ledger.get("roadside_fuel", 0)) == -_fuel_cost,
					"roadside ledger %d vs cost %d" % [int(GameState.ledger.get("roadside_fuel", 0)), _fuel_cost])
				_end()
	for fill: int in [0, 1, 50, 100, 150, -10]:
		_begin("morning fill to %d with cash 0" % fill)
		_new_run()
		GameState.cash = 0
		GameState.fuel = 20
		_loop.choose_route("yaba", fill)
		_expect(GameState.cash >= 0, "fuel bought into debt (cash %d)" % GameState.cash)
		_expect(_play_day() != "softlock", "soft-lock")
		_end()


# --- 4. event cards --------------------------------------------------------------------------

# Every outcome of every choice of every card: the effects applied are exactly the outcome's,
# flags are set, the day carries on.
func cases_cards() -> void:
	for card: Dictionary in Data.load_file("events")["cards"]:
		var snap: Dictionary = _card_setup(card)
		var choices: Array = card["choices"] as Array
		for i: int in choices.size():
			var choice: Dictionary = choices[i] as Dictionary
			var outcomes: Array = choice["outcomes"] as Array
			var seen: Dictionary = {}
			for attempt: int in 80:
				if seen.size() == outcomes.size():
					break
				_begin("card %s, choice %d \"%s\"" % [card["id"], i, choice["label"]])
				_restore_card(card, snap)  # after _begin: _begin clears the card on screen
				Rng.seed_with(attempt * 7919 + i * 31 + 1)
				var before: Dictionary = GameState.to_dict().duplicate(true)  # to_dict shares the upgrades
				var bonus: int = GameState.mod("goodwill_bonus")
				_events.choose(i)
				var idx: int = -1
				for j: int in outcomes.size():
					if str((outcomes[j] as Dictionary)["result"]) == _events.last_result and not seen.has(j):
						idx = j
				if idx < 0:
					_case = ""  # an outcome already checked: not a new case
					continue
				seen[idx] = true
				_case += ", outcome %d" % idx
				_check_outcome(choice, outcomes[idx] as Dictionary, before, bonus)
				_end()
			for j: int in outcomes.size():
				if not seen.has(j) and int((outcomes[j] as Dictionary).get("weight", 1)) > 0:
					_begin("card %s, choice %d, outcome %d" % [card["id"], i, j])
					_expect(false, "never rolled in 80 tries")
					_end()
	_case = ""


func _card_setup(card: Dictionary) -> Dictionary:
	_begin("")
	_case = ""
	_new_run()
	GameState.cash = 50000
	GameState.fuel = 5
	for f: Variant in card.get("requires_flags", []) as Array:
		GameState.flags.append(str(f))
	for c: Dictionary in card["choices"]:
		var needs: String = str(c.get("needs_upgrade", ""))
		if needs != "":
			GameState.upgrades[needs] = 1
	var routes: Array = card.get("routes", ["yaba"]) as Array
	_loop.choose_route(str(routes[0]))
	GameState.phase = "card"
	GameState.stop = 1
	GameState.card_id = str(card["id"])
	return GameState.to_dict()


func _restore_card(card: Dictionary, snap: Dictionary) -> void:
	GameState.from_dict(snap)
	_events.current = card


func _check_outcome(choice: Dictionary, outcome: Dictionary, before: Dictionary, bonus: int) -> void:
	var want: Dictionary = (outcome.get("effects", {}) as Dictionary).duplicate()
	var cost: int = int(choice.get("cost", 0))
	if cost > 0:
		want["cash"] = int(want.get("cash", 0)) - cost
	match str(outcome.get("music", "")):
		"blow":
			want["music_stop"] = 2
		"stop":
			want["music_stop"] = 1
	var got: Dictionary = {}
	for k: Variant in _choice_fx:
		got[str(k)] = int(_choice_fx[k])
	var want_int: Dictionary = {}
	for k: Variant in want:
		want_int[str(k)] = int(want[k])
	_expect(got == want_int, "effects %s, expected %s" % [got, want_int])
	_expect(GameState.cash - int(before["cash"]) == int(want_int.get("cash", 0)), "cash moved %d" % (GameState.cash - int(before["cash"])))
	for m: String in GameState.METERS:
		var d: int = int(want_int.get(m, 0))
		if m == "goodwill" and d > 0:
			d += bonus
		var expect_v: int = clampi(int(before[m]) + d, 0, 100)
		_expect(int(GameState.get(m)) == expect_v, "%s is %d, expected %d" % [m, int(GameState.get(m)), expect_v])
	if want_int.has("fuel"):
		var tank: int = int((Data.game()["fuel"] as Dictionary)["tank"])
		_expect(GameState.fuel >= 0 and GameState.fuel <= tank, "fuel %d after a fuel card" % GameState.fuel)
	for f: Variant in (choice.get("set_flags", []) as Array) + (outcome.get("set_flags", []) as Array):
		_expect(str(f) in GameState.flags, "flag %s not set" % f)
	for k: String in want_int:
		_expect(k in ["cash", "goodwill", "bus", "park", "fuel", "music_stop"], "unknown effect key '%s' (ignored by apply)" % k)
	if bool(choice.get("uses_upgrade", false)):
		var needs: String = str(choice["needs_upgrade"])
		_expect(GameState.upgrade_level(needs) == int((before["upgrades"] as Dictionary).get(needs, 0)) - 1,
			"%s not used up" % needs)
	if GameState.ended_reason == "":
		_expect(GameState.phase == "route", "phase %s after the card, expected route" % GameState.phase)
		_expect(_stops == 1, "the next stop did not start after the card")


# Broke and with no upgrades, every card still has a choice the player can tap.
func cases_cards_never_stuck() -> void:
	for card: Dictionary in Data.load_file("events")["cards"]:
		_begin("card %s with cash -5000 and no upgrades" % card["id"])
		_new_run()
		GameState.cash = -int(Data.game()["debt_limit"])
		_events.current = card
		var ok: int = 0
		for i: int in _events.visible_choices():
			if _events.can_afford(i):
				ok += 1
		_expect(ok >= 1, "no choice can be tapped")
		_events.current = {}
		_end()


# Route-only cards show only on their routes; low-fuel cards only at or below max_fuel.
func cases_card_eligibility() -> void:
	var cards: Array = Data.load_file("events")["cards"] as Array
	var base: int = 0
	for c: Dictionary in cards:
		if (c.get("requires_flags", []) as Array).is_empty():
			base += 1
	for card: Dictionary in cards:
		if card.has("routes"):
			for route: String in _route_ids():
				_begin("card %s on %s" % [card["id"], route])
				_new_run()
				GameState.route_id = route
				GameState.fuel = 0
				var want: bool = route in (card["routes"] as Array)
				_expect(_events._eligible(card, base) == want, "eligible should be %s" % want)
				_end()
		if card.has("max_fuel"):
			for fuel: int in [0, int(card["max_fuel"]), int(card["max_fuel"]) + 1, 100]:
				_begin("card %s with fuel %d" % [card["id"], fuel])
				_new_run()
				GameState.route_id = str((card.get("routes", ["yaba"]) as Array)[0])
				GameState.fuel = fuel
				_expect(_events._eligible(card, base) == (fuel <= int(card["max_fuel"])), "eligible wrong")
				_end()


# --- 5. shop, mechanic, service --------------------------------------------------------------

func cases_shop() -> void:
	for u: Dictionary in Data.load_file("upgrades")["upgrades"]:
		var id: String = str(u["id"])
		var levels: Array = u["levels"] as Array
		for level: int in range(levels.size() + 1):
			for short: int in [1, 0]:
				_begin("buy %s at level %d, cash %s" % [id, level, "price - 1" if short == 1 else "price"])
				_new_run()
				GameState.upgrades[id] = level
				if level == 0:
					GameState.upgrades.erase(id)
				var price: int = _shop.next_price(id)
				GameState.cash = maxi(price - short, 0)
				var cash: int = GameState.cash
				var ok: bool = level < levels.size() and short == 0
				_expect(_shop.can_buy(id) == ok, "can_buy should be %s" % ok)
				_expect(_shop.buy(id) == ok, "buy should be %s" % ok)
				_expect(GameState.upgrade_level(id) == (level + 1 if ok else level), "level %d" % GameState.upgrade_level(id))
				_expect(GameState.cash == (cash - price if ok else cash), "cash %d" % GameState.cash)
				_end()
	for p: Dictionary in Data.load_file("upgrades")["paints"]:
		var pid: String = str(p["id"])
		for cash: int in [int(p["price"]) - 1, int(p["price"])]:
			_begin("paint %s with cash %d" % [pid, cash])
			_new_run()
			GameState.cash = cash
			var ok: bool = pid != GameState.paint and cash >= int(p["price"])
			_expect(_shop.paint(pid) == ok, "paint should be %s" % ok)
			_expect(GameState.cash == (cash - int(p["price"]) if ok else cash), "cash %d after painting" % GameState.cash)
			_end()
	_begin("buy an unknown upgrade")
	_new_run()
	GameState.cash = 99999
	_expect(not _shop.buy("rocket"), "bought an unknown upgrade")
	_expect(not _shop.paint("rainbow"), "bought an unknown paint")
	_end()
	var repair: Dictionary = Data.game()["repair"] as Dictionary
	var service: Dictionary = Data.game()["service"] as Dictionary
	for phase: String in ["morning", "route"]:
		for bus: int in [50, 100]:
			for cash: int in [0, 5000]:
				for used: bool in [false, true]:
					_begin("repair and service: %s, bus %d, cash %d, used %s" % [phase, bus, cash, used])
					_new_run()
					GameState.phase = phase
					GameState.bus = bus
					GameState.cash = cash
					if used:
						GameState.bought_today = {"repair": 99, "service": 99}
					var r_ok: bool = phase == "morning" and bus < 100 and cash >= int(repair["price"]) and not used
					_expect(_loop.repair() == r_ok, "repair should be %s" % r_ok)
					GameState.bus = bus
					GameState.cash = cash
					var s_ok: bool = bus < 100 and cash >= int(service["price"]) and not used
					_expect(_shop.service() == s_ok, "service should be %s" % s_ok)
					_expect(GameState.bus <= 100, "bus above 100")
					_end()


# --- 6. crew ---------------------------------------------------------------------------------

func cases_crew() -> void:
	var start: Dictionary = Data.game()["start"] as Dictionary
	for b: Dictionary in Data.load_file("crew")["buses"]:
		for d: Dictionary in Data.load_file("crew")["drivers"]:
			_begin("crew %s + %s plays a day" % [b["id"], d["id"]])
			_new_run(str(b["id"]), str(d["id"]))
			_expect(GameState.bus_type == str(b["id"]) and GameState.driver == str(d["id"]), "crew not set")
			var cash: int = int(start["cash"]) + int((b.get("start", {}) as Dictionary).get("cash", 0)) \
				+ int((d.get("start", {}) as Dictionary).get("cash", 0))
			_expect(GameState.cash == cash, "starting cash %d, expected %d" % [GameState.cash, cash])
			for m: String in GameState.METERS:
				var v: int = int(GameState.get(m))
				_expect(v > 0 and v < 100, "starts with %s at %d" % [m, v])
			_loop.choose_route(GameState.routes_today[0], 100)
			_expect(_play_day() != "softlock", "soft-lock")
			_end()
	for pair: Array in [["spaceship", "sola"], ["classic", "nobody"], ["", ""]]:
		_begin("unknown crew %s" % str(pair))
		_new_run(str(pair[0]), str(pair[1]))
		_expect(Data.has("crew", "buses", GameState.bus_type) and Data.has("crew", "drivers", GameState.driver), "unknown crew kept")
		_end()


# --- 7. weather x route x fare call x squeeze ------------------------------------------------

func cases_weather_grid() -> void:
	for w: Dictionary in Data.game()["weather"]:
		for route: String in _route_ids():
			for call: String in ["cheap", "normal", "high"]:
				for squeeze: bool in [false, true]:
					_begin("%s, %s, %s%s" % [w["id"], route, call, " + squeeze" if squeeze else ""])
					_new_run()
					GameState.weather = str(w["id"])
					GameState.day_mods = {}
					for k: String in (w["mods"] as Dictionary):
						GameState.day_mods[k] = int((w["mods"] as Dictionary)[k])
					GameState.fuel_price = GameState.pct(30, int(w["fuel_price_pct"]))
					_loop.choose_route(route, 100)
					_expect(_play_day(call, squeeze) != "softlock", "soft-lock")
					_expect(_arrivals > 0 or GameState.ended_reason != "", "no passenger all day")
					_end()


# --- 8. saves --------------------------------------------------------------------------------

# Continue at every phase: the app is killed, the save is loaded into fresh systems, the day
# finishes with the ledger adding up.
func cases_continue() -> void:
	var moments: Dictionary = {
		"morning": func() -> bool: return true,
		"route": func() -> bool: return GameState.phase == "route" and GameState.stop >= 1,
		"card": func() -> bool: return not _events.current.is_empty(),
		"evening": func() -> bool: return GameState.phase == "evening",
	}
	for phase: String in moments:
		for s: int in 5:
			_begin("continue at the %s (seed %d)" % [phase, s])
			_new_run()
			Rng.seed_with(s * 101 + 3)
			if phase != "morning":
				_loop.choose_route("oshodi", 100)
				if phase == "evening":
					_play_day()
				elif not _play_until(moments[phase] as Callable):
					_expect(false, "never reached the %s" % phase)
					_end()
					continue
			var saved: Dictionary = GameState.to_dict()
			var rng: int = Rng.state
			_drop_systems()
			GameState.reset()
			GameState.from_dict(saved)
			Rng.state = rng
			_systems()
			_expect(GameState.to_dict() == saved, "the save does not round-trip")
			var resumed: String = _loop.resume()
			_expect(resumed == phase, "resumed at %s, expected %s" % [resumed, phase])
			if resumed == "card":
				_events.resume()
				_expect(not _events.current.is_empty(), "the card did not come back")
			if resumed == "morning":
				_loop.choose_route(GameState.routes_today[0], 100)
			if resumed == "evening":
				_loop.next_day()
				_loop.choose_route(GameState.routes_today[0], 100)
			_expect(_play_day() != "softlock", "soft-lock after Continue")
			_end()


# Damaged and odd saves load, resume and play a day without errors or soft-locks.
func cases_damaged_saves() -> void:
	var good: Dictionary = _good_save()
	var mutations: Dictionary = {
		"empty file": "",
		"not JSON": "garbage{",
		"a list": "[1, 2]",
		"run is a number": {"run": 5},
		"wrong types": {"cash": [1], "flags": 7, "ledger": "x", "stop": {}, "phase": 3},
		"stop 99 mid-route": {"phase": "route", "stop": 99},
		"stop -1 mid-route": {"phase": "route", "stop": -1},
		"unknown route mid-route": {"phase": "route", "route_id": "atlantis"},
		"unknown card on screen": {"phase": "card", "card_id": "ufo"},
		"card on an unknown route": {"phase": "card", "route_id": "atlantis"},
		"fuel -50": {"fuel": -50},
		"fuel 99999": {"fuel": 99999},
		"day 0": {"day": 0},
		"day 99": {"day": 99},
		"goodwill 0": {"goodwill": 0},
		"park 100": {"park": 100},
		"upgrade level 9": {"upgrades": {"seat_covers": 9, "warp_drive": 2}},
		"unknown bus and driver": {"bus_type": "jet", "driver": "ghost"},
		"bus full of riders": {"onboard": [9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9]},
		"no routes this morning": {"phase": "morning", "routes_today": []},
		"unknown routes this morning": {"phase": "morning", "routes_today": ["atlantis", "narnia"]},
		"cards planned after stop 50": {"phase": "route", "stop": 0, "card_after": [50, -3]},
		"rng not a number": {"rng": "abc"},
		"negative strikes": {"owner_strikes": -5},
		"cash 1e15": {"cash": 1000000000000000},
	}
	for name: String in mutations:
		_begin("damaged save: " + name)
		_check_ledger = false
		var m: Variant = mutations[name]
		var text: String = ""
		if typeof(m) == TYPE_STRING:
			text = str(m)
		elif (m as Dictionary).has("run"):
			text = JSON.stringify(m)
		else:
			var run: Dictionary = good.duplicate(true)
			for k: Variant in m as Dictionary:
				run[k] = (m as Dictionary)[k]
			text = JSON.stringify({"run": run, "meta": {}})
		var f: FileAccess = FileAccess.open(SAVE, FileAccess.WRITE)
		f.store_string(text)
		f.close()
		_drop_systems()
		GameState.reset()
		SaveStore.path = SAVE
		var loaded: bool = SaveStore.load_run()
		SaveStore.take_loaded()
		_systems()
		var phase: String = _loop.resume() if loaded else "morning"
		if phase == "card":
			_events.resume()
		if not loaded:
			_new_run()
		_invariants("after loading")
		if GameState.ended_reason == "":
			if phase == "morning":
				_expect(not GameState.routes_today.is_empty(), "the Morning offers no routes (soft-lock)")
				var valid: Array[String] = []
				for r: String in GameState.routes_today:
					if Data.has("routes", "routes", r):
						valid.append(r)
				_expect(valid.size() == GameState.routes_today.size(), "the Morning offers unknown routes %s" % str(GameState.routes_today))
				if not valid.is_empty():
					_loop.choose_route(valid[0], 100)
			elif phase == "evening":
				_loop.next_day()
				if GameState.ended_reason == "" and not GameState.routes_today.is_empty():
					_loop.choose_route(GameState.routes_today[0], 100)
			if GameState.phase != "morning":
				_expect(_play_day() != "softlock", "soft-lock after loading")
		_expect(GameState.day >= 1, "day %d" % GameState.day)
		_end()


func _good_save() -> Dictionary:
	_case = ""
	_new_run()
	Rng.seed_with(42)
	_loop.choose_route("yaba", 100)
	_play_until(func() -> bool: return GameState.stop >= 1)
	var run: Dictionary = GameState.to_dict()
	run["rng"] = str(Rng.state)
	return run


# --- 9. daily route --------------------------------------------------------------------------

func cases_daily() -> void:
	_begin("daily route: two starts roll the same day")
	_loop.start_run(true)
	var a: Dictionary = {"routes": GameState.routes_today.duplicate(), "weather": GameState.weather, "fuel": GameState.fuel_price}
	_loop.choose_route(GameState.routes_today[0], 100)
	_play_until(func() -> bool: return not _pax.current.is_empty())
	var pa: String = "%s/%s" % [_pax.current.get("fare", 0), _pax.current.get("type", "")]
	_loop.start_run(true)
	var b: Dictionary = {"routes": GameState.routes_today.duplicate(), "weather": GameState.weather, "fuel": GameState.fuel_price}
	_loop.choose_route(GameState.routes_today[0], 100)
	_play_until(func() -> bool: return not _pax.current.is_empty())
	var pb: String = "%s/%s" % [_pax.current.get("fare", 0), _pax.current.get("type", "")]
	_expect(a == b, "morning differs: %s vs %s" % [a, b])
	_expect(pa == pb, "first passenger differs: %s vs %s" % [pa, pb])
	_expect(GameState.is_daily, "not marked daily")
	_end()
	SaveStore.autosave = true
	for run: Array in [[3, 500, 3, 500], [5, 100, 5, 100], [2, 9000, 5, 100]]:
		_begin("daily best after day %d then day %d" % [run[0], run[2]])
		DirAccess.remove_absolute(SAVE)
		SaveStore.path = SAVE
		for k: int in [0, 2]:
			_run_ends = 0  # two runs in this case
			_loop.start_run(true)
			GameState.day = int(run[k])
			GameState.cash = int(run[k + 1])
			GameState.apply({"bus": -100})
		var best: Dictionary = SaveStore.daily_best()
		_expect(int(best.get("day", 0)) == maxi(int(run[0]), int(run[2])), "best day %s" % str(best))
		_end()
	SaveStore.autosave = false


# --- 10. whole weeks -------------------------------------------------------------------------

func cases_weeks() -> void:
	for s: int in 12:
		_begin("a whole week with the perfect bot (seed %d)" % s)
		_new_run()
		Rng.seed_with(s * 977 + 5)
		for d: int in 8:
			if GameState.ended_reason != "":
				break
			_loop.choose_route(GameState.routes_today[d % GameState.routes_today.size()], 100)
			if _play_day("normal", s % 2 == 0) == "softlock":
				break
			_loop.next_day()
		_expect(GameState.ended_reason != "", "the week never ended")
		_expect(GameState.day <= int(Data.game()["days_in_week"]), "played past the week (day %d)" % GameState.day)
		_expect(_run_ends == 1, "run_ended fired %d times" % _run_ends)
		_end()
	_begin("Day 1 loss: every passenger walks off")
	_new_run()
	GameState.goodwill = 5
	_loop.choose_route("oshodi", 100)
	for i: int in 20000:
		if GameState.ended_reason != "":
			break
		if not _events.current.is_empty():
			_events.choose(_events.visible_choices()[0])
		elif _pax.awaiting_call:
			_pax.call_fare("normal")
		_pax.tick(DT)  # nobody gives change: patience runs out
	_expect(GameState.ended_reason == "no_goodwill", "ended '%s'" % GameState.ended_reason)
	_expect(GameState.day == 1, "day %d" % GameState.day)
	_end()


# --- 11. screens -----------------------------------------------------------------------------

# The Route scene with its own systems: Back and Pause on every screen, a card, running dry,
# every run end screen. Back on the crew and run end screens goes to the main menu (a scene
# change), so it is checked by what the button would do, not pressed.
func cases_screens() -> void:
	_drop_systems()  # the Route scene makes its own; two DayLoops would both run the day
	var route: Node = (load("res://src/scenes/route.tscn") as PackedScene).instantiate()
	add_child(route)
	await get_tree().process_frame
	var crew: CrewScreen = route.get("_crew") as CrewScreen
	var pause: PauseScreen = route.get("_pause") as PauseScreen
	var loop: DayLoop = route.get("_loop") as DayLoop
	var events: Events = route.get("_events") as Events
	var pax: Passengers = route.get("_pax") as Passengers
	var change: Change = route.get("_change") as Change
	_begin("new run opens the crew screen")
	_expect(crew.visible, "crew screen not shown")
	_end()

	_begin("crew Start opens the Morning")
	crew.visible = false  # what the crew screen's Start button does before it signals
	route.call("_on_crew_chosen", "classic", "sola")
	await get_tree().process_frame
	_expect((route.get("_morning") as Control).visible, "Morning not shown")
	_end()

	for screen: String in ["morning", "shop", "route", "card", "fuel stop", "evening"]:
		_begin("Back on the %s opens Pause, Back again closes it" % screen)
		await _screen_to(route, screen, loop, events, pax, change)
		route.call("_on_back")
		await get_tree().process_frame
		_expect(pause.visible and get_tree().paused, "Pause did not open")
		pause.call("_back")
		await get_tree().process_frame
		_expect(not pause.visible and not get_tree().paused, "Pause did not close")
		_end()

	_begin("Pause > Settings > Back > Back")
	pause.open()
	var settings: Control = pause.get("_settings") as Control
	settings.visible = true
	pause.call("_back")
	_expect(not settings.visible and pause.visible, "Back from Settings should return to Pause")
	pause.call("_back")
	_expect(not pause.visible and not get_tree().paused, "Pause did not close")
	_end()

	_begin("run ends: score card after the short beat, no Pause on Back")
	GameState.apply({"bus": -100})
	route.call("_on_back")  # Back during the 0.8 s beat before the score card
	_expect(not pause.visible, "Back during the run end beat opened Pause")
	for i: int in 40:
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	var end_screen: RunEndScreen = route.get("_run_end") as RunEndScreen
	_expect(end_screen.visible, "run end screen not shown")
	_expect(not pause.visible, "Pause shown at the run end")
	_end()

	for reason: String in REASONS:
		for daily: bool in [false, true]:
			_begin("run end screen for %s%s" % [reason, " (daily)" if daily else ""])
			GameState.is_daily = daily
			GameState.ended_reason = reason
			end_screen.show_result(reason)
			await get_tree().process_frame
			if daily:
				_expect(end_screen.share_text() != "", "empty share text")
			_end()
	_begin("leaving the Route scene")
	route.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_end()
	_begin("main menu opens")
	var menu: Node = (load("res://src/ui/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await get_tree().process_frame
	menu.queue_free()
	await get_tree().process_frame
	_end()
	_systems()


# Puts the Route scene on one screen, using its own systems.
func _screen_to(route: Node, screen: String, loop: DayLoop, events: Events, pax: Passengers, change: Change) -> void:
	if GameState.ended_reason != "" or GameState.phase != "morning":
		loop.start_run(false)
	var morning: Morning = route.get("_morning") as Morning
	morning.show_day()
	await get_tree().process_frame
	if screen == "morning":
		return
	if screen == "shop":
		GameState.day = 2
		(route.get("_shop_screen") as ShopScreen).open()
		await get_tree().process_frame
		return
	if screen == "fuel stop":
		GameState.fuel = 0
		loop.choose_route("yaba", 0)
		for i: int in 10:
			await get_tree().process_frame
		_expect(int(route.get("_roadside")) > 0 or int(route.get("_roadside_pending")) > 0, "no out-of-fuel stop")
		return
	loop.choose_route("ikorodu", 100)
	await get_tree().process_frame
	if screen == "route":
		return
	var want: Callable = func() -> bool: return not events.current.is_empty()
	if screen == "evening":
		want = func() -> bool: return GameState.phase == "evening"
	var saved: Array = [_pax, _change, _events]
	_pax = pax
	_change = change
	_events = events
	for i: int in 20000:
		if bool(want.call()) or GameState.ended_reason != "":
			break
		_bot_step()
	_pax = saved[0] as Passengers
	_change = saved[1] as Change
	_events = saved[2] as Events
	await get_tree().process_frame
	_expect(bool(want.call()), "never reached the %s" % screen)
