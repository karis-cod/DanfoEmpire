# Shop: buy upgrade levels and paint jobs with cash. No nodes, no UI. Upgrades and paints
# live in data/upgrades.json; their effects are read where they apply through GameState.mod(key).
class_name Shop
extends RefCounted


# Buys the next level (Spare tyre: one more tyre).
func buy(upgrade_id: String) -> bool:
	if not can_buy(upgrade_id):
		return false
	GameState.apply({"cash": -next_price(upgrade_id)})
	GameState.upgrades[upgrade_id] = GameState.upgrade_level(upgrade_id) + 1
	EventBus.upgrade_bought.emit(upgrade_id)
	return true


# Below the top level, cash in hand covers the price (no buying into debt), run still going.
func can_buy(upgrade_id: String) -> bool:
	var price: int = next_price(upgrade_id)
	return GameState.ended_reason == "" and price >= 0 and GameState.cash >= price


# Price of the next level; -1 at the top level or for an unknown id.
func next_price(upgrade_id: String) -> int:
	if not Data.has("upgrades", "upgrades", upgrade_id):
		return -1
	var levels: Array = Data.find("upgrades", "upgrades", upgrade_id)["levels"] as Array
	var level: int = GameState.upgrade_level(upgrade_id)
	return int((levels[level] as Dictionary)["price"]) if level < levels.size() else -1


# One paint job at a time: repainting replaces the old one.
func paint(paint_id: String) -> bool:
	if not can_paint(paint_id):
		return false
	GameState.apply({"cash": -int(Data.find("upgrades", "paints", paint_id)["price"])})
	GameState.paint = paint_id
	EventBus.upgrade_bought.emit("paint_" + paint_id)
	return true


func can_paint(paint_id: String) -> bool:
	if GameState.ended_reason != "" or paint_id == GameState.paint or not Data.has("upgrades", "paints", paint_id):
		return false
	return GameState.cash >= int(Data.find("upgrades", "paints", paint_id)["price"])
