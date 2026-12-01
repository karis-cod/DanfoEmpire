# Morning (screen 2): "Where to today?" and one button per route. Tapping a route starts the day.
# Sits below the top bar inside the Route scene, so the systems keep running between screens.
class_name Morning
extends Control

const CREAM: Color = Color("#F6ECD9")
const INK: Color = Color("#16130F")
const MUTED: Color = Color("#7A6A58")
const BAD: Color = Color("#B3261E")

var loop: DayLoop
var _box: VBoxContainer


func _ready() -> void:
	anchor_right = 1.0
	anchor_top = 0.16
	anchor_bottom = 1.0
	var bg: ColorRect = ColorRect.new()
	bg.color = CREAM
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


func show_day() -> void:
	for c: Node in _box.get_children():
		c.queue_free()
	var bus: BusArt = BusArt.new()
	bus.art_scale = 0.6
	_box.add_child(bus)
	_box.add_child(_label("Day %d" % GameState.day, 80, INK))
	_box.add_child(_label("Where to today?", 52, MUTED))
	var note: String = _status()
	if note != "":
		_box.add_child(_label(note, 44, BAD))
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(spacer)
	for r: Dictionary in Data.load_file("routes").get("routes", []):
		var b: Button = Button.new()
		b.text = "%s\n%s" % [r["name"], r["hint"]]
		b.add_theme_font_size_override("font_size", 48)
		b.custom_minimum_size = Vector2(0, 190)
		b.pressed.connect(_pick.bind(str(r["id"])))
		_box.add_child(b)
	visible = true


# One warning line at most: debt first, then the last day.
func _status() -> String:
	if GameState.cash < 0:
		return "In debt: −₦%d. Limit ₦%d." % [absi(GameState.cash), int(Data.game()["debt_limit"])]
	if GameState.day >= int(Data.game()["days_in_week"]):
		return "Last day of the week!"
	return ""


func _pick(route_id: String) -> void:
	visible = false
	loop.choose_route(route_id)


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
