# The current run. The only place run state lives. UI reads it; systems write it.
extends Node

const METER_MIN: int = 0
const METER_MAX: int = 100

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


func to_dict() -> Dictionary:
	return {
		"day": day, "cash": cash, "goodwill": goodwill, "bus": bus, "park": park,
		"route_id": route_id, "routes_today": routes_today, "flags": flags, "upgrades": upgrades, "is_daily": is_daily,
	}


func from_dict(d: Dictionary) -> void:
	reset()
	day = int(d.get("day", day))
	cash = int(d.get("cash", cash))
	goodwill = clampi(int(d.get("goodwill", goodwill)), METER_MIN, METER_MAX)
	bus = clampi(int(d.get("bus", bus)), METER_MIN, METER_MAX)
	park = clampi(int(d.get("park", park)), METER_MIN, METER_MAX)
	route_id = str(d.get("route_id", route_id))
	is_daily = bool(d.get("is_daily", is_daily))
	for r: Variant in d.get("routes_today", []):
		routes_today.append(str(r))
	for f: Variant in d.get("flags", []):
		flags.append(str(f))
	for u: Variant in d.get("upgrades", []):
		upgrades.append(str(u))
