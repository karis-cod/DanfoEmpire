# Evening (screen 6): the day's profit, earned and spent, meter changes, then Next day.
# Sits below the top bar inside the Route scene. Not shown when the day ended the run.
class_name Evening
extends Control

signal next_pressed

const DARK: Color = Color("#221D17")
const SAND: Color = Color("#E6D3B3")
const GOOD: Color = Color("#7BD99B")  # Good #1F7A45 lightened for the dark background
const BAD: Color = Color("#FF8A80")   # Bad #B3261E lightened for the dark background
const METERS: Array[String] = ["goodwill", "bus", "park"]
const METER_NAMES: Dictionary = {"goodwill": "Goodwill", "bus": "Bus", "park": "Park"}

var loop: DayLoop
var _start: Dictionary = {}
var _box: VBoxContainer


func _ready() -> void:
	anchor_right = 1.0
	anchor_top = 0.16
	anchor_bottom = 1.0
	var bg: ColorRect = ColorRect.new()
	bg.color = DARK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	add_child(margin)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 24)
	margin.add_child(_box)
	visible = false
	EventBus.day_started.connect(_on_day_started)
	EventBus.day_ended.connect(_on_day_ended)


func _on_day_started(_day: int, _route_id: String) -> void:
	for m: String in METERS:
		_start[m] = int(GameState.get(m))


func _on_day_ended(ledger: Dictionary) -> void:
	if GameState.ended_reason != "":
		return
	for c: Node in _box.get_children():
		c.queue_free()
	var profit: int = int(ledger["earned"]) - int(ledger["spent"])
	_box.add_child(_label("Day %d done" % GameState.day, 64, SAND))
	_box.add_child(_label("%s₦%d %s today" % ["+" if profit >= 0 else "−", absi(profit),
		"profit" if profit >= 0 else "loss"], 96, GOOD if profit >= 0 else BAD))
	_box.add_child(_label("Earned ₦%d · Spent ₦%d" % [int(ledger["earned"]), int(ledger["spent"])], 44, SAND))
	for m: String in METERS:
		var change: int = int(GameState.get(m)) - int(_start.get(m, GameState.get(m)))
		var text: String = "%s  %s" % [METER_NAMES[m], _signed(change)]
		_box.add_child(_label(text, 48, GOOD if change > 0 else BAD if change < 0 else SAND))
	for warning: String in _warnings():
		_box.add_child(_label(warning, 44, BAD))
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(spacer)
	var next: Button = Button.new()
	next.text = "Next day"
	next.custom_minimum_size = Vector2(0, 190)
	next.pressed.connect(_on_next)
	_box.add_child(next)
	visible = true


func _warnings() -> Array[String]:
	var out: Array[String] = []
	if GameState.cash < 0:
		out.append("In debt: −₦%d. Limit ₦%d." % [absi(GameState.cash), int(Data.game()["debt_limit"])])
	for m: String in METERS:
		if int(GameState.get(m)) <= int(Data.game()["danger_at"]):
			out.append("%s is low!" % METER_NAMES[m])
	return out


func _on_next() -> void:
	visible = false
	loop.next_day()
	next_pressed.emit()


func _signed(v: int) -> String:
	if v > 0:
		return "▲ +%d" % v
	if v < 0:
		return "▼ −%d" % -v
	return "no change"


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
