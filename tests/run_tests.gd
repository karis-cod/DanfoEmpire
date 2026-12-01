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


func _ready() -> void:
	_run()
	print("tests: ", _checks, " checks, ", _failures, " failed")
	get_tree().quit(1 if _failures > 0 else 0)


func _run() -> void:
	check_harness()
	check_change()
	EventBus.day_ended.connect(func(_l: Dictionary) -> void: _days_ended += 1)
	EventBus.passenger_left.connect(func(_id: String) -> void: _left += 1)
	check_fake_and_meters()
	check_walk_off()
	check_full_day()
	check_bot_week()


# Placeholder change.gd examples; Karris replaces these with docs/RULES.md examples.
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
		pax.tick(0.1)
	expect_equal(_left > before, true, "a passenger walks off when ignored")
	expect_equal(GameState.goodwill < goodwill, true, "walk-off costs goodwill")
	meters = null


# A perfect bot finishes a Yaba day: earns money, bus wears, day_ended fires.
func check_full_day() -> void:
	var loop: DayLoop = DayLoop.new()
	var meters: Meters = Meters.new()
	var pax: Passengers = Passengers.new()
	var c: Change = Change.new()
	loop.start_run(false)
	Rng.seed_with(11)
	var cash: int = GameState.cash
	var bus: int = GameState.bus
	var days: int = _days_ended
	loop.choose_route("yaba")
	_play_until_day_end(pax, c, days)
	expect_equal(_days_ended, days + 1, "day ends after the last stop")
	expect_equal(GameState.cash > cash, true, "perfect change earns more than fuel")
	expect_equal(GameState.bus < bus, true, "bus wears per stop")
	meters = null


# Bot plays whole weeks on every route: the run always ends, never soft-locks.
func check_bot_week() -> void:
	var loop: DayLoop = DayLoop.new()
	var meters: Meters = Meters.new()
	var pax: Passengers = Passengers.new()
	var c: Change = Change.new()
	for route: String in ["yaba", "oshodi", "ikorodu"]:
		loop.start_run(false)
		Rng.seed_with(route.hash())
		for d: int in 10:
			if GameState.ended_reason != "":
				break
			loop.choose_route(route)
			_play_until_day_end(pax, c, _days_ended)
			loop.next_day()
		expect_equal(GameState.ended_reason != "", true, "run on %s ends (day %d)" % [route, GameState.day])
	meters = null


# Greedy perfect bot: rejects fakes, refuses discounts, largest note that fits.
func _play_until_day_end(pax: Passengers, c: Change, days: int) -> void:
	var notes: Array = Data.game()["notes"] as Array
	for i: int in 5000:
		if _days_ended > days or GameState.ended_reason != "":
			return
		if not pax.current.is_empty() and not c.done:
			if bool(pax.current["fake"]):
				c.reject_note()
			elif int(pax.current["discount"]) > 0 and not bool(pax.current["decided"]):
				pax.refuse_discount()
			else:
				for j: int in range(notes.size() - 1, -1, -1):
					if int(notes[j]) <= c.due - c.total():
						c.add_note(int(notes[j]))
						break
		pax.tick(0.1)
	expect_equal(true, false, "soft-lock: day never ended")


func check_harness() -> void:
	expect_equal(1 + 1, 2, "harness sanity")


func expect_equal(actual: Variant, expected: Variant, label: String) -> void:
	_checks += 1
	if actual != expected:
		_failures += 1
		printerr("SCRIPT ERROR: test failed: ", label, " expected ", expected, " got ", actual)
