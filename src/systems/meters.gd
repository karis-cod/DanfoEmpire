# Watches the meters and cash and ends the run. No nodes, no UI.
# Immediate checks after each meter change; cash and week end at the end of each day.
class_name Meters
extends RefCounted

const END_AT_ZERO: Dictionary = {"bus": "bus_dead", "goodwill": "no_goodwill", "park": "park_locked_out"}


func _init() -> void:
	EventBus.meter_changed.connect(_on_meter_changed)
	EventBus.day_ended.connect(_on_day_ended)


func _on_meter_changed(meter: String, _old: int, new_value: int) -> void:
	if GameState.ended_reason != "":
		return
	if new_value <= GameState.METER_MIN and END_AT_ZERO.has(meter):
		_end(str(END_AT_ZERO[meter]))
	elif meter == "park" and new_value >= GameState.METER_MAX:
		_end("park_takeover")
	elif new_value <= int(Data.game()["danger_at"]):
		EventBus.meter_in_danger.emit(meter)


func _on_day_ended(_ledger: Dictionary) -> void:
	if GameState.ended_reason != "":
		return
	if GameState.owner_strikes >= int(Data.game()["owner_strikes"]):
		_end("owner_took_bus")
	elif GameState.cash < -int(Data.game()["debt_limit"]):
		_end("broke")
	elif GameState.day >= int(Data.game()["days_in_week"]):
		_end("week_complete")


func _end(reason: String) -> void:
	GameState.ended_reason = reason
	EventBus.run_ended.emit(reason)
