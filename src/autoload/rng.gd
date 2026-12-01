# The only source of randomness. Seedable for the daily route.
extends Node

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


# A new random seed for a normal (not daily) run.
func fresh_seed() -> int:
	_rng.randomize()
	return _rng.seed


func seed_with(value: int) -> void:
	_rng.seed = value


# Daily seed: hash of the local date string YYYY-MM-DD.
func daily_seed() -> int:
	var d: Dictionary = Time.get_date_dict_from_system()
	return hash("%04d-%02d-%02d" % [d["year"], d["month"], d["day"]])


# Inclusive on both ends.
func int_range(low: int, high: int) -> int:
	return _rng.randi_range(low, high)


func chance(percent: int) -> bool:
	return _rng.randi_range(1, 100) <= percent


func pick(items: Array) -> Variant:
	if items.is_empty():
		return null
	return items[_rng.randi_range(0, items.size() - 1)]
