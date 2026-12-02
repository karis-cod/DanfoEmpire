# The passenger queue at each stop: who arrives, patience, walk-offs, student discount.
# No nodes: the Route scene calls tick(delta) every frame (the balance sim can too).
class_name Passengers
extends RefCounted

var current: Dictionary = {}
var patience_left: float = 0.0
var _waiting: int = 0
var _stop_index: int = 0
var _gap: float = -1.0
var _next_id: int = 0


func _init() -> void:
	EventBus.run_started.connect(_on_run_started)
	EventBus.stop_started.connect(_on_stop_started)
	EventBus.passenger_served.connect(_on_served)


# Passengers still waiting behind the front one ("+2 waiting").
func waiting() -> int:
	return _waiting


func tick(delta: float) -> void:
	if GameState.ended_reason != "":
		return
	if _gap >= 0.0:
		_gap -= delta
		if _gap < 0.0:
			_next()
		return
	if current.is_empty():
		return
	patience_left -= delta
	if patience_left <= 0.0:
		var p: Dictionary = current
		_clear_front()
		EventBus.passenger_left.emit(str(p["id"]))
		GameState.apply({"goodwill": int(p.get("goodwill_walkoff", 0))})


func grant_discount() -> void:
	if not _can_decide():
		return
	current["decided"] = true
	current["fare"] = int(current["fare"]) - int(current["discount"])
	_decide(int(current.get("goodwill_grant", 0)) + _type_bonus())


func refuse_discount() -> void:
	if not _can_decide():
		return
	current["decided"] = true
	_decide(int(current.get("goodwill_refuse", 0)))


# Extra Goodwill from this passenger type (driver, paint): type_goodwill_<id>.
func _type_bonus() -> int:
	return GameState.mod("type_goodwill_" + str(current.get("type", "")))


func _can_decide() -> bool:
	return not current.is_empty() and int(current.get("discount", 0)) > 0 and not bool(current["decided"])


# Re-announce the passenger so the change and the screen pick up the new fare.
func _decide(goodwill: int) -> void:
	GameState.apply({"goodwill": goodwill})
	if GameState.ended_reason == "":
		EventBus.passenger_arrived.emit(current)


# Drop anyone left over from a run that ended mid-stop.
func _on_run_started(_seed: int, _is_daily: bool) -> void:
	current = {}
	_waiting = 0
	_gap = -1.0


func _on_stop_started(stop_index: int, _stop_count: int) -> void:
	var riders: Array = _route()["riders"] as Array
	_waiting = Rng.int_range(int(riders[0]), int(riders[1])) + GameState.mod("extra_riders")
	if stop_index == 0:
		_waiting += GameState.mod("first_stop_riders")  # Park standing: loaded first, or last
	_waiting = maxi(_waiting, 1)
	_stop_index = stop_index
	current = {}
	_gap = travel_time()  # the drive to the stop; first rider comes after


# The drive between stops: slower when the Bus meter is low, faster when it is high.
static func travel_time() -> float:
	return float(Data.game()["travel_seconds"]) * maxi(100 + GameState.mod("travel_pct"), 20) / 100.0


func _on_served(result: String) -> void:
	if current.is_empty():
		return
	var goodwill: int = int(current.get("goodwill_" + result, 0))
	if goodwill > 0:
		goodwill += _type_bonus()  # Chinedu, Ese Oluwa paint
	_clear_front()
	if goodwill != 0:
		GameState.apply({"goodwill": goodwill})


func _clear_front() -> void:
	current = {}
	_gap = float(Data.game()["gap_seconds"])


func _next() -> void:
	_gap = -1.0
	if _waiting <= 0:
		current = {}
		EventBus.stop_cleared.emit(_stop_index)
		return
	_waiting -= 1
	current = _make()
	patience_left = float(current["patience"])
	EventBus.passenger_arrived.emit(current)


@warning_ignore("integer_division")
func _make() -> Dictionary:
	var type: Dictionary = _pick_type()
	var route: Dictionary = _route()
	var game: Dictionary = Data.game()
	var step: int = int(game["fare_step"])
	var fares: Array = route["fare"] as Array
	var fare: int = Rng.int_range(int(fares[0]) / step, int(fares[1]) / step) * step
	var notes: Array = game["paid_notes"] as Array
	var paid: int = int(notes.back())
	if str(type["pay"]) == "smallest":
		for n: Variant in notes:
			if int(n) > fare:
				paid = int(n)
				break
	var stop: String = str(Rng.pick(route["stops"] as Array))
	var p: Dictionary = type.duplicate()
	p["type"] = str(type["id"])
	p["id"] = str(_next_id)
	p["fare"] = fare
	p["paid"] = paid
	p["stop"] = stop
	var lines: Array = type["lines"] as Array
	p["line_index"] = Rng.int_range(0, lines.size() - 1)  # also picks the voice clip
	p["line"] = str(lines[int(p["line_index"])]).format({"stop": stop})
	p["patience"] = float(GameState.pct(int(float(type["patience"]) * 10), GameState.mod("patience_pct"))) / 10.0
	p["decided"] = false
	_next_id += 1
	return p


func _pick_type() -> Dictionary:
	var types: Array = Data.load_file("passengers")["types"] as Array
	var weights: Array[int] = []
	for t: Dictionary in types:
		weights.append(GameState.pct(int(t["weight"]), GameState.mod("type_weight_" + str(t["id"]))))
	return types[maxi(Rng.pick_weighted(weights), 0)] as Dictionary


func _route() -> Dictionary:
	return Data.find("routes", "routes", GameState.route_id)
