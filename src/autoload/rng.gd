# The only source of randomness. Seedable for the daily route.
extends Node

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var fixed_seed: int = 0  # set only by the demo video autopilot

# Where the generator is, so a resumed run rolls the same as before (SaveStore keeps it).
var state: int:
	get:
		return _rng.state
	set(value):
		_rng.state = value


func _init() -> void:
	_rng.randomize()


# A new random seed for a normal (not daily) run.
func fresh_seed() -> int:
	if fixed_seed != 0:  # demo video: the same run every time
		return fixed_seed
	_rng.randomize()
	return _rng.seed


func seed_with(value: int) -> void:
	_rng.seed = value


# Daily seed: hash of the local date string YYYY-MM-DD.
func daily_seed() -> int:
	return hash(today())


# Local date as YYYY-MM-DD: the daily route's key (same seed for everyone that day).
static func today() -> String:
	var d: Dictionary = Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [d["year"], d["month"], d["day"]]


# Inclusive on both ends.
func int_range(low: int, high: int) -> int:
	return _rng.randi_range(low, high)


func chance(percent: int) -> bool:
	return _rng.randi_range(1, 100) <= percent


# Index chosen with chance proportional to its weight; -1 when no weight is above 0.
func pick_weighted(weights: Array[int]) -> int:
	var total: int = 0
	for w: int in weights:
		total += maxi(w, 0)
	if total <= 0:
		return -1
	var roll: int = _rng.randi_range(1, total)
	for i: int in weights.size():
		roll -= maxi(weights[i], 0)
		if roll <= 0:
			return i
	return weights.size() - 1


func pick(items: Array) -> Variant:
	if items.is_empty():
		return null
	return items[_rng.randi_range(0, items.size() - 1)]
