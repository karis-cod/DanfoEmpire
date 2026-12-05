# Event cards: picks a card when DayLoop asks for one, rolls one of the chosen option's
# outcomes, applies it, and sets karma flags that unlock follow-up cards later in the run.
# No nodes, no UI. Cards live in data/events.json.
class_name Events
extends RefCounted

var current: Dictionary = {}   # the card on screen; empty when none
var last_result: String = ""   # the rolled outcome's line, for the result screen
var last_upgrade: String = ""  # the upgrade whose special choice was just picked, or ""
# Cards shown this run are in GameState.cards_seen, so the repeat rule survives a save.


# Methods, not lambdas: a lambda that uses a member keeps this object alive forever.
func _init() -> void:
	EventBus.event_card_requested.connect(_on_requested)


# Continue: shows the card that was on screen when the game closed. Same card, no reroll.
func resume() -> void:
	current = Data.find("events", "cards", GameState.card_id)
	if not current.is_empty():
		EventBus.event_card_shown.emit(GameState.card_id)


# The choices the player sees: one that needs an upgrade shows only when it is owned.
func visible_choices() -> Array[int]:
	var out: Array[int] = []
	var choices: Array = current.get("choices", []) as Array
	for i: int in choices.size():
		var needs: String = str((choices[i] as Dictionary).get("needs_upgrade", ""))
		if needs == "" or GameState.upgrade_level(needs) > 0:
			out.append(i)
	return out


# A choice's cost is cash paid up front: it needs that much cash in hand.
func can_afford(choice_index: int) -> bool:
	if not choice_index in visible_choices():
		return false
	var choices: Array = current.get("choices", []) as Array
	var cost: int = int((choices[choice_index] as Dictionary).get("cost", 0))
	return cost <= 0 or GameState.cash >= cost


func choose(choice_index: int) -> void:
	if not can_afford(choice_index):
		return
	var card: Dictionary = current
	current = {}
	var choice: Dictionary = (card["choices"] as Array)[choice_index] as Dictionary
	var outcomes: Array = choice["outcomes"] as Array
	var weights: Array[int] = []
	for oc: Dictionary in outcomes:
		weights.append(int(oc.get("weight", 1)))
	# Luck: the best outcome gets more weight from the driver (outcome_luck) and, on an
	# upgrade's own choice, from each level above 1.
	var luck: int = GameState.mod("outcome_luck")
	var needs: String = str(choice.get("needs_upgrade", ""))
	last_upgrade = needs
	if needs != "":
		luck += (GameState.upgrade_level(needs) - 1) * int(Data.game()["option_luck_per_level"])
	weights[_best(outcomes)] += maxi(luck, 0)
	var outcome: Dictionary = outcomes[maxi(Rng.pick_weighted(weights), 0)] as Dictionary
	last_result = str(outcome["result"])
	var effects: Dictionary = (outcome.get("effects", {}) as Dictionary).duplicate()
	var cost: int = int(choice.get("cost", 0))
	if cost > 0:
		effects["cash"] = int(effects.get("cash", 0)) - cost
	# Music cards: an outcome can kill the song ("music": "blow", the speaker pops) or turn it
	# off ("stop"). Passed on for AudioBus; GameState.apply ignores keys it does not know.
	match str(outcome.get("music", "")):
		"blow":
			effects["music_stop"] = 2
		"stop":
			effects["music_stop"] = 1
	if bool(choice.get("uses_upgrade", false)):  # Spare tyre: one tyre fewer
		GameState.upgrades[needs] = GameState.upgrade_level(needs) - 1
		if GameState.upgrade_level(needs) <= 0:
			GameState.upgrades.erase(needs)
	for f: Variant in (choice.get("set_flags", []) as Array) + (outcome.get("set_flags", []) as Array):
		if not str(f) in GameState.flags:
			GameState.flags.append(str(f))
	GameState.apply(effects)
	EventBus.event_choice_made.emit(str(card["id"]), choice_index, effects)


func _on_requested() -> void:
	if not GameState.script_cards.is_empty():  # demo video: cards in a set order
		_show(Data.find("events", "cards", GameState.script_cards.pop_front()))
		return
	var cards: Array = Data.load_file("events").get("cards", []) as Array
	var base_count: int = 0
	for c: Dictionary in cards:
		if (c.get("requires_flags", []) as Array).is_empty():
			base_count += 1
	var pool: Array = []
	var weights: Array[int] = []
	for c: Dictionary in cards:
		if _eligible(c, base_count):
			pool.append(c)
			weights.append(_weight(c))
	var i: int = Rng.pick_weighted(weights)
	if i < 0:
		# Nothing left to show: let the day go on rather than soft-lock.
		EventBus.event_choice_made.emit("", -1, {})
		return
	_show(pool[i] as Dictionary)


func _show(card: Dictionary) -> void:
	current = card
	var id: String = str(current["id"])
	GameState.cards_seen.append(id)
	GameState.card_id = id
	EventBus.event_card_shown.emit(id)


# Follow-ups need their karma flag and come once a run. A base card comes back only after
# card_repeat_after (70%) of the other base cards have shown since it last did.
func _eligible(card: Dictionary, base_count: int) -> bool:
	var id: String = str(card["id"])
	if card.has("max_fuel") and GameState.fuel > int(card["max_fuel"]):
		return false  # e.g. "Fuel light is on" only shows when the tank is low
	if card.has("routes") and not GameState.route_id in (card["routes"] as Array):
		return false  # route flavour: Obalende officers, Mile 12 market, Ikorodu long road
	var needs: Array = card.get("requires_flags", []) as Array
	if not needs.is_empty():
		if id in GameState.cards_seen:
			return false
		for f: Variant in needs:
			if not str(f) in GameState.flags:
				return false
		return true
	var history: Array[String] = GameState.cards_seen
	var last: int = history.rfind(id)
	if last < 0:
		return true
	var others: Array[String] = []
	for j: int in range(last + 1, history.size()):
		if history[j] != id and not history[j] in others:
			others.append(history[j])
	var needed: int = ceili(float(Data.game()["card_repeat_after"]) * float(base_count - 1))
	return _base_seen(others) >= needed


func _base_seen(ids: Array[String]) -> int:
	var n: int = 0
	for id: String in ids:
		if (Data.find("events", "cards", id).get("requires_flags", []) as Array).is_empty():
			n += 1
	return n


# Meter levels on now that make this card more likely, for the card's "why" line.
func boosted_by(card: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for l: Dictionary in GameState.meter_levels():
		var mods: Dictionary = l["mods"] as Dictionary
		if int(mods.get("card_weight_" + str(card.get("icon", "")), 0)) > 0 \
				or (bool(card.get("breakdown", false)) and int(mods.get("breakdown_weight", 0)) > 0):
			out.append(l)
	return out


func _weight(card: Dictionary) -> int:
	var w: int = int(card.get("weight", 1))
	if bool(card.get("breakdown", false)):  # Engine tune and the Bus meter
		w = GameState.pct(w, GameState.mod("breakdown_weight"))
	return GameState.pct(w, GameState.mod("card_weight_" + str(card.get("icon", ""))))


# Index of the outcome that is best for the player: Goodwill + Bus + Park + cash/100.
@warning_ignore("integer_division")
func _best(outcomes: Array) -> int:
	var best: int = 0
	var best_score: int = -1000000
	for i: int in outcomes.size():
		var e: Dictionary = (outcomes[i] as Dictionary).get("effects", {}) as Dictionary
		var score: int = int(e.get("goodwill", 0)) + int(e.get("bus", 0)) + int(e.get("park", 0)) + int(e.get("cash", 0)) / 100
		if score > best_score:
			best = i
			best_score = score
	return best
