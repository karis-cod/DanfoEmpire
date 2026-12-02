# Event cards: picks a card when DayLoop asks for one, applies the chosen effects,
# sets flags for follow-up cards. No nodes, no UI. Cards live in data/events.json.
class_name Events
extends RefCounted

var current: Dictionary = {}  # the card on screen; empty when none
var absorbed: bool = false    # the last choice's Bus hit was taken by an upgrade (Spare tyre)
var _seen_today: Array[String] = []
var _seen_run: Array[String] = []


# Methods, not lambdas: a lambda that uses a member keeps this object alive forever.
func _init() -> void:
	EventBus.run_started.connect(_on_run_started)
	EventBus.day_started.connect(_on_day_started)
	EventBus.event_card_requested.connect(_on_requested)


func _on_run_started(_seed: int, _is_daily: bool) -> void:
	_seen_run = []


func _on_day_started(_day: int, _route_id: String) -> void:
	_seen_today = []


# A choice that costs cash needs that much cash in hand.
func can_afford(choice_index: int) -> bool:
	var choices: Array = current.get("choices", []) as Array
	if choice_index < 0 or choice_index >= choices.size():
		return false
	var cash: int = int(((choices[choice_index] as Dictionary)["effects"] as Dictionary).get("cash", 0))
	return cash >= 0 or GameState.cash >= -cash


func choose(choice_index: int) -> void:
	if not can_afford(choice_index):
		return
	var card: Dictionary = current
	current = {}
	var choice: Dictionary = (card["choices"] as Array)[choice_index] as Dictionary
	var effects: Dictionary = (choice["effects"] as Dictionary).duplicate()
	absorbed = int(effects.get("bus", 0)) < 0 and _use_upgrade("absorb_bus_hit")
	if absorbed:
		effects.erase("bus")
	for f: Variant in choice.get("set_flags", []):
		if not str(f) in GameState.flags:
			GameState.flags.append(str(f))
	GameState.apply(effects)
	EventBus.event_choice_made.emit(str(card["id"]), choice_index, effects)


func _on_requested() -> void:
	var pool: Array = []
	var weights: Array[int] = []
	for c: Dictionary in Data.load_file("events").get("cards", []):
		if _eligible(c):
			pool.append(c)
			weights.append(_weight(c))
	var i: int = Rng.pick_weighted(weights)
	if i < 0:
		# Nothing left to show: let the day go on rather than soft-lock.
		EventBus.event_choice_made.emit("", -1, {})
		return
	current = pool[i] as Dictionary
	var id: String = str(current["id"])
	_seen_today.append(id)
	_seen_run.append(id)
	EventBus.event_card_shown.emit(id)


# Not twice in a day. Follow-ups need their flags and come once a run.
func _eligible(card: Dictionary) -> bool:
	var id: String = str(card["id"])
	var needs: Array = card.get("requires_flags", []) as Array
	if id in _seen_today or (not needs.is_empty() and id in _seen_run):
		return false
	for f: Variant in needs:
		if not str(f) in GameState.flags:
			return false
	return true


@warning_ignore("integer_division")
func _weight(card: Dictionary) -> int:
	var w: int = int(card.get("weight", 1))
	if bool(card.get("breakdown", false)):
		w = w * (100 + GameState.upgrade_mod("breakdown_weight")) / 100  # Engine tune
	return w


# Uses up one owned upgrade that has this mod, and flags it "used_<id>" for the shop.
func _use_upgrade(mod: String) -> bool:
	for u: Dictionary in Data.load_file("upgrades").get("upgrades", []):
		var id: String = str(u["id"])
		if id in GameState.upgrades and int((u["mods"] as Dictionary).get(mod, 0)) > 0:
			GameState.upgrades.erase(id)
			if not "used_" + id in GameState.flags:
				GameState.flags.append("used_" + id)
			return true
	return false
