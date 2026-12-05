# The current run. The only place run state lives. UI reads it; systems write it.
extends Node

const METER_MIN: int = 0
const METER_MAX: int = 100
const METERS: Array[String] = ["goodwill", "bus", "park"]
const METER_NAMES: Dictionary = {"goodwill": "Goodwill", "bus": "Bus", "park": "Park"}

var day: int = 1
var cash: int = 0
var goodwill: int = 50
var bus: int = 100
var park: int = 50
var route_id: String = ""
var routes_today: Array[String] = []  # the routes the Morning screen offers today
var flags: Array[String] = []
var upgrades: Dictionary = {}  # upgrade id -> level (1 to 3); Spare tyre: tyres carried
var bus_type: String = "classic"  # data/crew.json, picked before Day 1
var driver: String = "sola"
var paint: String = "yellow"      # data/upgrades.json paints, bought in the shop
var fuel: int = 0                 # tank units (game.json fuel.tank = full)
var fuel_price: int = 0           # naira per unit today
var onboard: Array[int] = []      # one entry per rider on the bus: the stop index they get off at
var fare_call: String = "normal"  # the last fare called (game.json fare_calls), kept as the default
var owner_strikes: int = 0        # missed owner's deliveries; owner_strikes in game.json ends the run
var delivery_paid: bool = true    # was last evening's delivery paid
var day_mods: Dictionary = {}     # mods that last until the end of today (squeezing in riders)
var bought_today: Dictionary = {} # once-a-day buys done this morning: "repair", "service" -> count
var weather: String = "clear"     # today's condition (game.json "weather"); its mods are in day_mods
var is_daily: bool = false
var ended_reason: String = ""  # set once by Meters when the run ends
# Where the day is, so Continue resumes at the exact stop (SaveStore saves all of this).
var phase: String = "morning"       # "morning" | "route" | "card" | "evening"
var stop: int = 0                   # stop being played; in "card", the stop after the card
var card_after: Array[int] = []     # stop indexes followed by an event card today
var card_id: String = ""            # the card on screen in "card"
var cards_seen: Array[String] = []  # card ids in the order shown this run (repeat rule)
var ledger: Dictionary = {}         # today's ledger so far: line id -> naira
var day_start: Dictionary = {}      # cash and meters when today's route began
# Demo video only (src/autoload/demo.gd): passenger types and card ids to use next, in order.
# Empty in normal play; never saved.
var script_types: Array[String] = []
var script_cards: Array[String] = []


func reset() -> void:
	day = 1
	cash = 0
	goodwill = 50
	bus = 100
	park = 50
	route_id = ""
	routes_today = []
	flags = []
	upgrades = {}
	bus_type = "classic"
	driver = "sola"
	paint = "yellow"
	fuel = 0
	fuel_price = 0
	onboard = []
	fare_call = "normal"
	owner_strikes = 0
	delivery_paid = true
	day_mods = {}
	bought_today = {}
	weather = "clear"
	is_daily = false
	ended_reason = ""
	phase = "morning"
	stop = 0
	card_after = []
	card_id = ""
	cards_seen = []
	ledger = {}
	day_start = {}
	script_types = []
	script_cards = []


# Systems change cash and meters only through here: clamps meters to 0..100 and
# emits cash_changed / meter_changed. effects: {"cash": -500, "park": 5, ...}
func apply(effects: Dictionary) -> void:
	for key: String in effects:
		var amount: int = int(effects[key])
		if key == "cash":
			var old_cash: int = cash
			cash += amount
			EventBus.cash_changed.emit(old_cash, cash)
		elif key == "fuel":  # fuel cards: units into the tank (the top bar reads it at the next stop)
			fuel = clampi(fuel + amount, 0, int((Data.game()["fuel"] as Dictionary)["tank"]))
		elif key in ["goodwill", "bus", "park"]:
			if key == "goodwill" and amount > 0:
				amount += mod("goodwill_bonus")
			var old: int = int(get(key))
			var value: int = clampi(old + amount, METER_MIN, METER_MAX)
			set(key, value)
			EventBus.meter_changed.emit(key, old, value)


# Everything that changes a number in play, summed: upgrades, meter levels, bus, driver, paint.
# Systems read effects only through here, e.g. mod("extra_riders").
func mod(key: String) -> int:
	return upgrade_mod(key) + meter_mod(key) + crew_mod(key) + int(day_mods.get(key, 0))


# Seats in the bus picked for the week (data/crew.json).
func seats() -> int:
	return int(Data.find("crew", "buses", bus_type).get("seats", 14))


func seats_free() -> int:
	return maxi(seats() - onboard.size(), 0)


# One modifier summed over owned upgrades at their level. See data/upgrades.json.
func upgrade_mod(key: String) -> int:
	var total: int = 0
	for u: Dictionary in Data.load_file("upgrades").get("upgrades", []):
		var level: int = upgrade_level(str(u["id"]))
		if level > 0:
			var levels: Array = u["levels"] as Array
			total += int(((levels[mini(level, levels.size()) - 1] as Dictionary)["mods"] as Dictionary).get(key, 0))
	return total


func upgrade_level(id: String) -> int:
	return int(upgrades.get(id, 0))


# The bus and driver picked for the week and the paint job: data/crew.json and upgrades.json.
func crew_mod(key: String) -> int:
	var total: int = 0
	for entry: Dictionary in [Data.find("crew", "buses", bus_type), Data.find("crew", "drivers", driver),
			Data.find("upgrades", "paints", paint)]:
		total += int((entry.get("mods", {}) as Dictionary).get(key, 0))
	return total


# Meter levels on right now (data/meter_effects.json), e.g. Bus 25 turns on "bus_low".
func meter_levels() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m: String in METERS:
		out.append_array(levels_at(m, int(get(m))))
	return out


# The levels this meter would have at this value (the Route scene compares old and new).
func levels_at(meter: String, value: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for l: Dictionary in Data.load_file("meter_effects").get("levels", []):
		if str(l["meter"]) != meter:
			continue
		if (l.has("above") and value >= int(l["above"])) or (l.has("below") and value <= int(l["below"])):
			out.append(l)
	return out


# One modifier summed over the meter levels that are on, like upgrade_mod.
func meter_mod(key: String) -> int:
	var total: int = 0
	for l: Dictionary in meter_levels():
		total += int((l["mods"] as Dictionary).get(key, 0))
	return total


# A value changed by a percent mod, never below 10% of itself: pct(10, -15) = 8.
@warning_ignore("integer_division")
static func pct(value: int, percent: int) -> int:
	return value * maxi(100 + percent, 10) / 100


func to_dict() -> Dictionary:
	return {
		"day": day, "cash": cash, "goodwill": goodwill, "bus": bus, "park": park,
		"route_id": route_id, "routes_today": routes_today, "flags": flags, "upgrades": upgrades, "is_daily": is_daily,
		"bus_type": bus_type, "driver": driver, "paint": paint, "fuel": fuel, "fuel_price": fuel_price,
		"onboard": onboard, "fare_call": fare_call, "owner_strikes": owner_strikes,
		"delivery_paid": delivery_paid, "day_mods": day_mods, "bought_today": bought_today, "weather": weather,
		"phase": phase, "stop": stop, "card_after": card_after, "card_id": card_id, "cards_seen": cards_seen,
		"ledger": ledger, "day_start": day_start,
	}


# Reads a save. Anything missing or of the wrong type keeps its fresh value: never crashes.
func from_dict(d: Dictionary) -> void:
	reset()
	day = maxi(_num(d.get("day"), day), 1)
	cash = _num(d.get("cash"), cash)
	goodwill = clampi(_num(d.get("goodwill"), goodwill), METER_MIN, METER_MAX)
	bus = clampi(_num(d.get("bus"), bus), METER_MIN, METER_MAX)
	park = clampi(_num(d.get("park"), park), METER_MIN, METER_MAX)
	route_id = str(d.get("route_id", route_id))
	is_daily = typeof(d.get("is_daily")) == TYPE_BOOL and bool(d.get("is_daily"))
	phase = str(d.get("phase", phase))
	if not phase in ["morning", "route", "card", "evening"]:
		phase = "morning"
	stop = _num(d.get("stop"), stop)
	card_id = str(d.get("card_id", card_id))
	for r: Variant in _list(d.get("routes_today")):
		routes_today.append(str(r))
	for f: Variant in _list(d.get("flags")):
		flags.append(str(f))
	var saved_upgrades: Variant = d.get("upgrades")
	if typeof(saved_upgrades) == TYPE_DICTIONARY:
		for id: Variant in saved_upgrades as Dictionary:
			var level: int = clampi(_num((saved_upgrades as Dictionary)[id], 0), 0, 3)
			if level > 0 and Data.has("upgrades", "upgrades", str(id)):
				upgrades[str(id)] = level
	for key: String in ["bus_type", "driver", "paint"]:
		var file: String = "upgrades" if key == "paint" else "crew"
		var list: String = str({"bus_type": "buses", "driver": "drivers", "paint": "paints"}[key])
		if Data.has(file, list, str(d.get(key, ""))):
			set(key, str(d.get(key)))
	for c: Variant in _list(d.get("card_after")):
		card_after.append(_num(c, -1))
	for c: Variant in _list(d.get("cards_seen")):
		cards_seen.append(str(c))
	ledger = _numbers(d.get("ledger"))
	bought_today = _numbers(d.get("bought_today"))
	if Data.has("game", "weather", str(d.get("weather", ""))):
		weather = str(d.get("weather"))
	fuel = clampi(_num(d.get("fuel"), fuel), 0, int((Data.game()["fuel"] as Dictionary)["tank"]))
	fuel_price = maxi(_num(d.get("fuel_price"), fuel_price), 0)
	for o: Variant in _list(d.get("onboard")):
		onboard.append(_num(o, 0))
	if (Data.game()["fare_calls"] as Dictionary).has(str(d.get("fare_call", ""))):
		fare_call = str(d.get("fare_call"))
	owner_strikes = maxi(_num(d.get("owner_strikes"), 0), 0)
	delivery_paid = typeof(d.get("delivery_paid")) != TYPE_BOOL or bool(d.get("delivery_paid"))
	day_mods = _numbers(d.get("day_mods"))
	day_start = _numbers(d.get("day_start"))


static func _num(v: Variant, fallback: int) -> int:
	return int(v) if typeof(v) in [TYPE_INT, TYPE_FLOAT] else fallback


static func _list(v: Variant) -> Array:
	return v as Array if typeof(v) == TYPE_ARRAY else []


# A {key: number} dictionary, dropping anything that is not a number.
static func _numbers(v: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(v) == TYPE_DICTIONARY:
		for k: Variant in v as Dictionary:
			var n: Variant = (v as Dictionary)[k]
			if typeof(n) in [TYPE_INT, TYPE_FLOAT]:
				out[str(k)] = int(n)
	return out
