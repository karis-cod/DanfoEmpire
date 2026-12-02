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
var upgrades: Array[String] = []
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


func reset() -> void:
	day = 1
	cash = 0
	goodwill = 50
	bus = 100
	park = 50
	route_id = ""
	routes_today = []
	flags = []
	upgrades = []
	is_daily = false
	ended_reason = ""
	phase = "morning"
	stop = 0
	card_after = []
	card_id = ""
	cards_seen = []
	ledger = {}
	day_start = {}


# Systems change cash and meters only through here: clamps meters to 0..100 and
# emits cash_changed / meter_changed. effects: {"cash": -500, "park": 5, ...}
func apply(effects: Dictionary) -> void:
	for key: String in effects:
		var amount: int = int(effects[key])
		if key == "cash":
			var old_cash: int = cash
			cash += amount
			EventBus.cash_changed.emit(old_cash, cash)
		elif key in ["goodwill", "bus", "park"]:
			if key == "goodwill" and amount > 0:
				amount += upgrade_mod("goodwill_bonus")
			var old: int = int(get(key))
			var value: int = clampi(old + amount, METER_MIN, METER_MAX)
			set(key, value)
			EventBus.meter_changed.emit(key, old, value)


# One modifier summed over owned upgrades, e.g. upgrade_mod("extra_riders"). See data/upgrades.json.
func upgrade_mod(key: String) -> int:
	var total: int = 0
	for u: Dictionary in Data.load_file("upgrades").get("upgrades", []):
		if str(u["id"]) in upgrades:
			total += int((u["mods"] as Dictionary).get(key, 0))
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
	for u: Variant in _list(d.get("upgrades")):
		upgrades.append(str(u))
	for c: Variant in _list(d.get("card_after")):
		card_after.append(_num(c, -1))
	for c: Variant in _list(d.get("cards_seen")):
		cards_seen.append(str(c))
	ledger = _numbers(d.get("ledger"))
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
