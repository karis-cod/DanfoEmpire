# Each stop: the drive there, riders getting off, the waiting crowd, the fare call (how
# many board, at what price), then the queue one by one: patience, walk-offs, discounts.
# No nodes: the Route scene calls tick(delta) every frame (the balance sim can too).
class_name Passengers
extends RefCounted

var current: Dictionary = {}
var patience_left: float = 0.0
var _waiting: int = 0
var _stop_index: int = 0
var _gap: float = -1.0
var _next_id: int = 0
var awaiting_call: bool = false  # at the stop, waiting for call_fare()
var crowd: int = 0               # people waiting at this stop
var _arrived: bool = false       # the drive to this stop is over


func _init() -> void:
	EventBus.run_started.connect(_on_run_started)
	EventBus.stop_started.connect(_on_stop_started)
	EventBus.passenger_served.connect(_on_served)


# Passengers still waiting behind the front one ("+2 waiting").
func waiting() -> int:
	return _waiting


# How a fare call would go here: {"board": riders who take a seat, "extra": how many more
# could be squeezed in, "fare": a typical fare at that call}.
@warning_ignore("integer_division")
func preview(call: String) -> Dictionary:
	var c: Dictionary = _call(call)
	var accept: int = crowd * int(c["accept_pct"]) / 100
	var board: int = mini(accept, GameState.seats_free())
	var fares: Array = _route()["fare"] as Array
	var extra: int = mini(accept - board, int((Data.game()["squeeze"] as Dictionary)["max_extra"]))
	return {"board": board, "extra": maxi(extra, 0), "fare": _fare_at((int(fares[0]) + int(fares[1])) / 2, call)}


# The conductor shouts the fare. squeeze: also pack in extra riders past the seats (more
# cash; wears the bus and makes officer cards likelier for the rest of the day).
func call_fare(call: String, squeeze: bool = false) -> void:
	if not awaiting_call or not (Data.game()["fare_calls"] as Dictionary).has(call):
		return
	awaiting_call = false
	GameState.fare_call = call
	var p: Dictionary = preview(call)
	_waiting = int(p["board"])
	var effects: Dictionary = {}
	var goodwill: int = int(_call(call)["goodwill"])
	if goodwill != 0 and _waiting > 0:
		effects["goodwill"] = goodwill
	if squeeze and int(p["extra"]) > 0:
		var cfg: Dictionary = Data.game()["squeeze"] as Dictionary
		_waiting += int(p["extra"])
		effects["bus"] = -int(p["extra"]) * int(cfg["bus_per_extra"])
		GameState.day_mods["card_weight_officer"] = int(GameState.day_mods.get("card_weight_officer", 0)) \
			+ int(p["extra"]) * int(cfg["officer_card_pct_per_extra"])
	if not effects.is_empty():
		GameState.apply(effects)
	_gap = float(Data.game()["gap_seconds"])


func tick(delta: float) -> void:
	if GameState.ended_reason != "" or awaiting_call:
		return
	if _gap >= 0.0:
		_gap -= delta
		if _gap < 0.0:
			if _arrived:
				_next()
			else:
				_arrive()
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
	awaiting_call = false


func _on_stop_started(stop_index: int, _stop_count: int) -> void:
	_waiting = 0
	_stop_index = stop_index
	_arrived = false
	awaiting_call = false
	current = {}
	_gap = travel_time()  # the drive to the stop; then the crowd and the fare call


# At the stop: riders for here get off, the crowd gathers, the conductor must call the fare.
func _arrive() -> void:
	_arrived = true
	var off: Array[int] = []
	for o: int in GameState.onboard:
		if o > _stop_index:
			off.append(o)
	GameState.onboard = off
	var range_: Array = _route()["crowd"] as Array
	crowd = Rng.int_range(int(range_[0]), int(range_[1])) + GameState.mod("extra_riders")
	if _stop_index == 0:
		crowd += GameState.mod("first_stop_riders")  # Park standing: loaded first, or last
	crowd = maxi(crowd, 1)
	awaiting_call = true
	_gap = -1.0
	EventBus.stop_arrived.emit(crowd, GameState.seats_free())


# The drive between stops: slower when the Bus meter is low, faster when it is high.
static func travel_time() -> float:
	return float(Data.game()["travel_seconds"]) * maxi(100 + GameState.mod("travel_pct"), 20) / 100.0


func _on_served(result: String) -> void:
	if current.is_empty():
		return
	var goodwill: int = int(current.get("goodwill_" + result, 0))
	if goodwill > 0:
		goodwill += _type_bonus()  # Chinedu, Ese Oluwa paint
	if result in ["exact", "overpaid", "accepted_fake"]:
		GameState.onboard.append(int(current.get("dest", _stop_index + 1)))  # takes a seat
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
	var scripted: bool = not GameState.script_types.is_empty()  # demo video: never an exact payer
	var type: Dictionary = _pick_type()
	var route: Dictionary = _route()
	var game: Dictionary = Data.game()
	var step: int = int(game["fare_step"])
	var fares: Array = route["fare"] as Array
	var fare: int = _fare_at(Rng.int_range(int(fares[0]) / step, int(fares[1]) / step) * step, GameState.fare_call)
	var notes: Array = game["paid_notes"] as Array
	var paid: int = int(notes.back())
	if str(type["pay"]) == "smallest":
		for n: Variant in notes:
			if int(n) > fare:
				paid = int(n)
				break
	# Exact payers hand over the fare: one tap (Change.collect), no change to give.
	var exact: bool = not scripted and not bool(type["fake"]) and int(type["discount"]) == 0 and Rng.chance(int(game["exact_pay_pct"]))
	if exact:
		paid = fare
	var stops: Array = route["stops"] as Array
	var dest: int = Rng.int_range(mini(_stop_index + 1, stops.size() - 1), stops.size() - 1)  # a later stop
	var stop: String = str(stops[dest])
	var p: Dictionary = type.duplicate()
	p["exact"] = exact
	p["dest"] = dest
	p["type"] = str(type["id"])
	p["id"] = str(_next_id)
	p["fare"] = fare
	p["paid"] = paid
	p["stop"] = stop
	var lines: Array = type["lines"] as Array
	p["line_index"] = Rng.int_range(0, lines.size() - 1)
	p["line"] = str(lines[int(p["line_index"])]).format({"stop": stop})
	var patience_pct: int = GameState.mod("patience_pct") + int(_call(GameState.fare_call)["patience_pct"])
	p["patience"] = float(GameState.pct(int(float(type["patience"]) * 10), patience_pct)) / 10.0
	p["decided"] = false
	_next_id += 1
	return p


func _pick_type() -> Dictionary:
	if not GameState.script_types.is_empty():  # demo video: passengers in a set order
		return Data.find("passengers", "types", GameState.script_types.pop_front())
	var types: Array = Data.load_file("passengers")["types"] as Array
	var weights: Array[int] = []
	for t: Dictionary in types:
		weights.append(GameState.pct(int(t["weight"]), GameState.mod("type_weight_" + str(t["id"]))))
	return types[maxi(Rng.pick_weighted(weights), 0)] as Dictionary


func _call(call: String) -> Dictionary:
	return (Data.game()["fare_calls"] as Dictionary).get(call, {}) as Dictionary


# A fare moved by the call (Cheap -25%, High +40%), on the fare step, never below one step.
@warning_ignore("integer_division")
func _fare_at(base: int, call: String) -> int:
	var step: int = int(Data.game()["fare_step"])
	var pct: int = int(_call(call).get("fare_pct", 0)) + GameState.mod("fare_pct")  # call + weather
	return maxi(GameState.pct(base, pct) / step * step, step)


func _route() -> Dictionary:
	return Data.find("routes", "routes", GameState.route_id)
