# Run and day flow: start run, pick route, walk through the stops, end the day.
# No nodes, no UI. Talks to other systems only through EventBus.
class_name DayLoop
extends RefCounted

var _stop_count: int = 0
var _earned: int = 0
var _spent: int = 0


func _init() -> void:
	EventBus.cash_changed.connect(_on_cash_changed)
	EventBus.stop_cleared.connect(_on_stop_cleared)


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
	EventBus.run_started.emit(run_seed, is_daily)


func choose_route(route_id: String) -> void:
	if GameState.ended_reason != "":
		return
	var route: Dictionary = Data.find("routes", "routes", route_id)
	GameState.route_id = route_id
	_stop_count = (route["stops"] as Array).size()
	_earned = 0
	_spent = 0
	EventBus.day_started.emit(GameState.day, route_id)
	GameState.apply({"cash": -int(route["fuel"])})
	EventBus.stop_started.emit(0, _stop_count)


func next_day() -> void:
	if GameState.ended_reason != "":
		return
	GameState.day += 1


func _on_stop_cleared(stop_index: int) -> void:
	var route: Dictionary = Data.find("routes", "routes", GameState.route_id)
	GameState.apply({"bus": -int(route["wear"])})
	if GameState.ended_reason != "":
		return
	if stop_index + 1 < _stop_count:
		EventBus.stop_started.emit(stop_index + 1, _stop_count)
	else:
		EventBus.day_ended.emit({"earned": _earned, "spent": _spent, "lines": []})


func _on_cash_changed(old_value: int, new_value: int) -> void:
	if new_value > old_value:
		_earned += new_value - old_value
	else:
		_spent += old_value - new_value
