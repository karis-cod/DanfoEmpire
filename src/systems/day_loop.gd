# Run and day flow: start run, pick route, walk through the stops (with event cards
# between some of them), end the day with a ledger.
# No nodes, no UI. Talks to other systems only through EventBus.
class_name DayLoop
extends RefCounted

# Ledger line ids in the order the Evening screen lists them.
const LEDGER_LINES: Array[String] = ["fares", "change_lost", "fuel", "roadside_fuel", "cards", "delivery"]

# Day progress (stop, cards planned, ledger) lives in GameState so a save can resume it.
var _stop_count: int = 0
var _fare: int = 0
var _cash_at_arrival: int = 0


func _init() -> void:
	EventBus.stop_cleared.connect(_on_stop_cleared)
	EventBus.event_choice_made.connect(_on_event_choice_made)
	EventBus.passenger_arrived.connect(_on_passenger_arrived)
	EventBus.passenger_served.connect(_on_passenger_served)


# bus_type and driver come from the "Your crew" screen (data/crew.json); their "start"
# values are added to the starting cash and meters.
func start_run(is_daily: bool, bus_type: String = "classic", driver: String = "sola") -> void:
	GameState.reset()
	var run_seed: int = Rng.daily_seed() if is_daily else Rng.fresh_seed()
	Rng.seed_with(run_seed)
	var start: Dictionary = Data.game()["start"] as Dictionary
	GameState.cash = int(start["cash"])
	GameState.goodwill = int(start["goodwill"])
	GameState.bus = int(start["bus"])
	GameState.park = int(start["park"])
	GameState.fuel = int(start["fuel"])
	GameState.is_daily = is_daily
	if Data.has("crew", "buses", bus_type):
		GameState.bus_type = bus_type
	if Data.has("crew", "drivers", driver):
		GameState.driver = driver
	for entry: Dictionary in [Data.find("crew", "buses", GameState.bus_type), Data.find("crew", "drivers", GameState.driver)]:
		var extra: Dictionary = entry.get("start", {}) as Dictionary
		GameState.cash += int(extra.get("cash", 0))
		for m: String in GameState.METERS:
			GameState.set(m, clampi(int(GameState.get(m)) + int(extra.get(m, 0)), GameState.METER_MIN + 1, GameState.METER_MAX - 1))
	_offer_routes()
	EventBus.run_started.emit(run_seed, is_daily)


# fill: tank level to buy up to before leaving (Morning: Full / Half / None). Fuel costs
# today's price; with too little cash it buys what the cash covers.
@warning_ignore("integer_division")
func choose_route(route_id: String, fill: int = 0) -> void:
	if GameState.ended_reason != "":
		return
	var route: Dictionary = Data.find("routes", "routes", route_id)
	GameState.route_id = route_id
	_stop_count = (route["stops"] as Array).size()
	GameState.ledger = {}
	GameState.day_start = {"cash": GameState.cash, "goodwill": GameState.goodwill,
		"bus": GameState.bus, "park": GameState.park}
	_plan_cards()
	EventBus.day_started.emit(GameState.day, route_id)
	var units: int = clampi(fill - GameState.fuel, 0, int((Data.game()["fuel"] as Dictionary)["tank"]))
	if GameState.fuel_price > 0:
		units = mini(units, maxi(GameState.cash, 0) / GameState.fuel_price)
	if units > 0:
		GameState.fuel += units
		GameState.apply({"cash": -units * GameState.fuel_price})
		_add("fuel", -units * GameState.fuel_price)
	var horn: int = GameState.mod("daily_goodwill")  # Loud horn
	if horn != 0:
		GameState.apply({"goodwill": horn})
	if GameState.ended_reason == "":
		_start_stop(0)


func next_day() -> void:
	if GameState.ended_reason != "":
		return
	GameState.day += 1
	GameState.phase = "morning"
	_offer_routes()


# Morning mechanic: Bus up for cash, per_day times a day (game.json "repair"). Like the shop,
# it is bought before the day's route, so it is not in the evening ledger.
func repair() -> bool:
	if not can_repair():
		return false
	var cfg: Dictionary = Data.game()["repair"] as Dictionary
	GameState.bought_today["repair"] = int(GameState.bought_today.get("repair", 0)) + 1
	GameState.apply({"cash": -int(cfg["price"]), "bus": int(cfg["bus"])})
	return true


static func can_repair() -> bool:
	var cfg: Dictionary = Data.game()["repair"] as Dictionary
	if GameState.ended_reason != "" or GameState.phase != "morning" or GameState.bus >= GameState.METER_MAX:
		return false
	return int(GameState.bought_today.get("repair", 0)) < int(cfg["per_day"]) and GameState.cash >= int(cfg["price"])


# Fuel used per leg on this route (Long Body burns more).
static func fuel_need(route_id: String) -> int:
	return GameState.pct(int(Data.find("routes", "routes", route_id)["fuel_per_leg"]), GameState.mod("fuel_pct"))


# Continue: picks the run up where the save left it (SaveStore loaded GameState first).
# Restarts the saved stop or shows the evening again. Returns the phase, so the Route
# scene can show the Morning or have Events show the saved card.
func resume() -> String:
	var mid_day: bool = GameState.phase in ["route", "card"]
	if mid_day and Data.has("routes", "routes", GameState.route_id):
		_stop_count = (Data.find("routes", "routes", GameState.route_id)["stops"] as Array).size()
	if mid_day and (_stop_count == 0 or GameState.stop < 0 or GameState.stop >= _stop_count):
		GameState.phase = "morning"  # damaged save: replay the day from the Morning
	if GameState.phase == "card" and not Data.has("events", "cards", GameState.card_id):
		GameState.phase = "route"
	if GameState.phase == "morning" and not _routes_ok():
		_offer_routes()  # damaged save: no routes (or unknown ones) to pick would soft-lock the Morning
	if GameState.phase in ["route", "card"]:
		EventBus.day_started.emit(GameState.day, GameState.route_id)
	if GameState.phase == "route":
		_start_stop(GameState.stop, false)  # the save was made after this leg's fuel was burnt
	elif GameState.phase == "evening":
		EventBus.day_ended.emit(_make_ledger())
	return GameState.phase


static func _routes_ok() -> bool:
	if GameState.routes_today.is_empty():
		return false
	for r: String in GameState.routes_today:
		if not Data.has("routes", "routes", r):
			return false
	return true


func _start_stop(stop_index: int, burn: bool = true) -> void:
	if burn:
		_burn_fuel(stop_index)
	if GameState.ended_reason != "":
		return
	GameState.phase = "route"
	GameState.stop = stop_index
	EventBus.stop_started.emit(stop_index, _stop_count)


# The drive to the next stop burns fuel. If the tank cannot cover this leg, the roadside
# seller fills it for every leg left today plus a little spare (roadside_spare; at most a
# full tank) at the mark-up, so the tank never shows 0 right after buying.
func _burn_fuel(stop_index: int) -> void:
	var need: int = fuel_need(GameState.route_id)
	if GameState.fuel < need:
		var cfg: Dictionary = Data.game()["fuel"] as Dictionary
		var fill: int = clampi(need * (_stop_count - stop_index) + int(cfg["roadside_spare"]), need, int(cfg["tank"]))
		var cost: int = (fill - GameState.fuel) * GameState.fuel_price * int(cfg["roadside_mult"])
		GameState.fuel = fill - need
		GameState.apply({"cash": -cost})
		_add("roadside_fuel", -cost)
		EventBus.fuel_ran_out.emit(cost)
		return
	GameState.fuel -= need


# The owner's delivery, every evening: paid in full or it is a strike (3 = he takes the bus).
func _pay_owner() -> void:
	var owed: int = int(Data.find("crew", "buses", GameState.bus_type)["delivery"])
	GameState.delivery_paid = GameState.cash >= owed
	if GameState.delivery_paid:
		GameState.apply({"cash": -owed})
		_add("delivery", -owed)
	else:
		GameState.owner_strikes += 1


# A different set of routes each morning (routes_per_day of them), so no two days match.
func _offer_routes() -> void:
	var pool: Array = []
	for r: Dictionary in Data.load_file("routes").get("routes", []):
		pool.append(str(r["id"]))
	GameState.routes_today = []
	GameState.onboard = []
	GameState.day_mods = {}
	GameState.bought_today = {}
	var price: Array = (Data.game()["fuel"] as Dictionary)["price"] as Array
	GameState.fuel_price = Rng.int_range(int(price[0]), int(price[1]))
	for i: int in mini(int(Data.game()["routes_per_day"]), pool.size()):
		GameState.routes_today.append(str(pool.pop_at(Rng.int_range(0, pool.size() - 1))))
	_pick_weather()


# Today's condition (game.json "weather"): its mods last the whole day (day_mods), and
# fuel scarcity raises today's fuel price.
func _pick_weather() -> void:
	var list: Array = Data.game()["weather"] as Array
	var weights: Array[int] = []
	for w: Dictionary in list:
		weights.append(int(w["weight"]))
	var w: Dictionary = list[maxi(Rng.pick_weighted(weights), 0)] as Dictionary
	GameState.weather = str(w["id"])
	for key: String in (w["mods"] as Dictionary):
		GameState.day_mods[key] = int(GameState.day_mods.get(key, 0)) + int((w["mods"] as Dictionary)[key])
	GameState.fuel_price = GameState.pct(GameState.fuel_price, int(w["fuel_price_pct"]))


# Pick which gaps between stops get a card today (never after the last stop).
func _plan_cards() -> void:
	var per_day: Array = Data.game()["cards_per_day"] as Array
	var gaps: Array = range(_stop_count - 1)
	GameState.card_after = []
	for i: int in mini(Rng.int_range(int(per_day[0]), int(per_day[1])), gaps.size()):
		GameState.card_after.append(int(gaps.pop_at(Rng.int_range(0, gaps.size() - 1))))


func _on_stop_cleared(stop_index: int) -> void:
	var route: Dictionary = Data.find("routes", "routes", GameState.route_id)
	GameState.apply({"bus": -maxi(int(route["wear"]) + GameState.mod("wear"), 0)})
	if GameState.ended_reason != "":
		return
	if stop_index + 1 >= _stop_count:
		_pay_owner()
		GameState.phase = "evening"
		EventBus.day_ended.emit(_make_ledger())
	elif stop_index in GameState.card_after:
		GameState.phase = "card"
		GameState.stop = stop_index + 1
		EventBus.event_card_requested.emit()
	else:
		_start_stop(stop_index + 1)


func _on_event_choice_made(_card_id: String, _choice_index: int, effects: Dictionary) -> void:
	_add("cards", int(effects.get("cash", 0)))
	if GameState.ended_reason == "":
		_start_stop(GameState.stop)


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
	GameState.ledger[line] = int(GameState.ledger.get(line, 0)) + amount


# {"earned": int, "spent": int, "lines": [{"id": "fares", "amount": int}, ...]}
# earned − spent is exactly the day's cash change.
func _make_ledger() -> Dictionary:
	var earned: int = 0
	var spent: int = 0
	var lines: Array = []
	for id: String in LEDGER_LINES:
		var amount: int = int(GameState.ledger.get(id, 0))
		if amount == 0:
			continue
		lines.append({"id": id, "amount": amount})
		if amount > 0:
			earned += amount
		else:
			spent -= amount
	return {"earned": earned, "spent": spent, "lines": lines}
