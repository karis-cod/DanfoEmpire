# Run and day flow: start run, pick route, walk through the stops (with event cards
# between some of them), end the day with a ledger.
# No nodes, no UI. Talks to other systems only through EventBus.
class_name DayLoop
extends RefCounted

# Ledger line ids in the order the Evening screen lists them.
const LEDGER_LINES: Array[String] = ["fares", "change_lost", "fuel", "cards"]

var _stop_count: int = 0
var _next_stop: int = 0
var _card_after: Array[int] = []  # stop indexes followed by an event card today
var _ledger: Dictionary = {}      # line id -> naira, + earned, − spent
var _fare: int = 0
var _cash_at_arrival: int = 0


func _init() -> void:
	EventBus.stop_cleared.connect(_on_stop_cleared)
	EventBus.event_choice_made.connect(_on_event_choice_made)
	EventBus.passenger_arrived.connect(_on_passenger_arrived)
	EventBus.passenger_served.connect(_on_passenger_served)


func start_run(is_daily: bool) -> void:
	GameState.reset()
	var run_seed: int = Rng.daily_seed() if is_daily else Rng.fresh_seed()
	Rng.seed_with(run_seed)
	var start: Dictionary = Data.game()["start"] as Dictionary
	GameState.cash = int(start["cash"])
	GameState.goodwill = int(start["goodwill"])
	GameState.bus = int(start["bus"])
	GameState.park = int(start["park"])
	GameState.is_daily = is_daily
	_offer_routes()
	EventBus.run_started.emit(run_seed, is_daily)


func choose_route(route_id: String) -> void:
	if GameState.ended_reason != "":
		return
	var route: Dictionary = Data.find("routes", "routes", route_id)
	GameState.route_id = route_id
	_stop_count = (route["stops"] as Array).size()
	_ledger = {}
	_plan_cards()
	EventBus.day_started.emit(GameState.day, route_id)
	GameState.apply({"cash": -int(route["fuel"])})
	_add("fuel", -int(route["fuel"]))
	var horn: int = GameState.upgrade_mod("daily_goodwill")  # Loud horn
	if horn != 0:
		GameState.apply({"goodwill": horn})
	if GameState.ended_reason == "":
		EventBus.stop_started.emit(0, _stop_count)


func next_day() -> void:
	if GameState.ended_reason != "":
		return
	GameState.day += 1
	_offer_routes()


# A different set of routes each morning (routes_per_day of them), so no two days match.
func _offer_routes() -> void:
	var pool: Array = []
	for r: Dictionary in Data.load_file("routes").get("routes", []):
		pool.append(str(r["id"]))
	GameState.routes_today = []
	for i: int in mini(int(Data.game()["routes_per_day"]), pool.size()):
		GameState.routes_today.append(str(pool.pop_at(Rng.int_range(0, pool.size() - 1))))


# Pick which gaps between stops get a card today (never after the last stop).
func _plan_cards() -> void:
	var per_day: Array = Data.game()["cards_per_day"] as Array
	var gaps: Array = range(_stop_count - 1)
	_card_after = []
	for i: int in mini(Rng.int_range(int(per_day[0]), int(per_day[1])), gaps.size()):
		_card_after.append(int(gaps.pop_at(Rng.int_range(0, gaps.size() - 1))))


func _on_stop_cleared(stop_index: int) -> void:
	var route: Dictionary = Data.find("routes", "routes", GameState.route_id)
	GameState.apply({"bus": -int(route["wear"])})
	if GameState.ended_reason != "":
		return
	if stop_index + 1 >= _stop_count:
		EventBus.day_ended.emit(_make_ledger())
	elif stop_index in _card_after:
		_next_stop = stop_index + 1
		EventBus.event_card_requested.emit()
	else:
		EventBus.stop_started.emit(stop_index + 1, _stop_count)


func _on_event_choice_made(_card_id: String, _choice_index: int, effects: Dictionary) -> void:
	_add("cards", int(effects.get("cash", 0)))
	if GameState.ended_reason == "":
		EventBus.stop_started.emit(_next_stop, _stop_count)


func _on_passenger_arrived(p: Dictionary) -> void:
	_fare = int(p.get("fare", 0))
	_cash_at_arrival = GameState.cash


func _on_passenger_served(result: String) -> void:
	var delta: int = GameState.cash - _cash_at_arrival
	if result in ["exact", "overpaid"]:
		_add("fares", _fare)
		_add("change_lost", delta - _fare)
	else:
		_add("change_lost", delta)  # fake note: accepted loses the change, rejected costs 0


func _add(line: String, amount: int) -> void:
	_ledger[line] = int(_ledger.get(line, 0)) + amount


# {"earned": int, "spent": int, "lines": [{"id": "fares", "amount": int}, ...]}
# earned − spent is exactly the day's cash change.
func _make_ledger() -> Dictionary:
	var earned: int = 0
	var spent: int = 0
	var lines: Array = []
	for id: String in LEDGER_LINES:
		var amount: int = int(_ledger.get(id, 0))
		if amount == 0:
			continue
		lines.append({"id": id, "amount": amount})
		if amount > 0:
			earned += amount
		else:
			spent -= amount
	return {"earned": earned, "spent": spent, "lines": lines}
