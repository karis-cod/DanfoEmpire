# Shop: buy upgrades with cash. No nodes, no UI. Upgrades live in data/upgrades.json;
# their effects are read where they apply through GameState.upgrade_mod(key).
class_name Shop
extends RefCounted


func buy(upgrade_id: String) -> bool:
	if not can_buy(upgrade_id):
		return false
	GameState.apply({"cash": -int(Data.find("upgrades", "upgrades", upgrade_id)["price"])})
	GameState.upgrades.append(upgrade_id)
	EventBus.upgrade_bought.emit(upgrade_id)
	return true


# Not owned, cash in hand covers the price (no buying into debt), run still going.
func can_buy(upgrade_id: String) -> bool:
	if GameState.ended_reason != "" or upgrade_id in GameState.upgrades:
		return false
	var u: Dictionary = Data.find("upgrades", "upgrades", upgrade_id)
	return not u.is_empty() and GameState.cash >= int(u["price"])
