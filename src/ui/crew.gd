# "Your crew" (before Day 1): pick the bus and the driver for the week. Each changes how the
# week plays (data/crew.json). Locked ones cost reputation, earned at the end of each run.
# Covers the whole Route scene, top bar included; emits start_pressed, the Route scene starts the run.
class_name CrewScreen
extends Control

signal start_pressed(bus_type: String, driver: String)

const CREAM: Color = Color("#F6ECD9")
const PAPER: Color = Color("#FFFAF0")
const INK: Color = Color("#16130F")
const MUTED: Color = Color("#7A6A58")
const YELLOW: Color = Color("#F7C600")
const GOOD: Color = Color("#1F7A45")

var _bus: String = "classic"
var _driver: String = "sola"
var _box: VBoxContainer
var _preview: BusArt
var _driver_art: IconArt
var _rep: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = CREAM
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	add_child(margin)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 20)
	margin.add_child(col)
	col.add_child(_label("Your crew", 80, INK))
	_rep = _label("", 40, MUTED)
	col.add_child(_rep)
	var art: HBoxContainer = HBoxContainer.new()
	art.alignment = BoxContainer.ALIGNMENT_CENTER
	art.add_theme_constant_override("separation", 24)
	col.add_child(art)
	_preview = BusArt.new()
	_preview.art_scale = 0.45
	_preview.paint_id = "yellow"
	art.add_child(_preview)
	_driver_art = IconArt.new("driver", 170)
	art.add_child(_driver_art)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 16)
	scroll.add_child(_box)
	var start: Button = Button.new()
	start.text = "Start the week"
	start.custom_minimum_size = Vector2(0, 190)
	start.add_theme_font_size_override("font_size", 64)
	start.pressed.connect(func() -> void:
		visible = false
		start_pressed.emit(_bus, _driver))
	col.add_child(start)
	visible = false


# Shows the screen with last run's picks (if still unlocked) selected.
func open() -> void:
	_bus = GameState.bus_type
	_driver = GameState.driver
	_refresh()
	visible = true


func _refresh() -> void:
	for c: Node in _box.get_children():
		c.queue_free()
	_rep.text = "Reputation: %d  (earned at the end of each run)" % SaveStore.reputation()
	_preview.bus_id = _bus
	_driver_art.shirt = Color(str(Data.find("crew", "drivers", _driver)["shirt"]))
	_box.add_child(_label("Bus (all week)", 52, INK))
	for b: Dictionary in Data.load_file("crew")["buses"]:
		_box.add_child(_option(b, _bus))
	_box.add_child(_label("Driver (all week)", 52, INK))
	for d: Dictionary in Data.load_file("crew")["drivers"]:
		_box.add_child(_option(d, _driver))


# One bus or driver: picked (yellow), open (paper), or locked with an Unlock button.
func _option(entry: Dictionary, picked: String) -> Button:
	var id: String = str(entry["id"])
	var cost: int = int(entry["unlock"])
	var unlocked: bool = SaveStore.is_unlocked(id, cost)
	var b: Button = Button.new()
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(0, 150)
	b.add_theme_font_size_override("font_size", 36)
	var desc: String = str(entry["desc"])
	if entry.has("seats"):  # buses: seats and the owner's daily delivery
		desc += "\n%d seats · owner wants ₦%d a day" % [int(entry["seats"]), int(entry["delivery"])]
	b.text = "%s\n%s" % [entry["name"], desc]
	var bg: Color = YELLOW if id == picked else PAPER
	if not unlocked:
		bg = CREAM.darkened(0.08)
		b.text = "%s  ·  Unlock for %d reputation\n%s" % [entry["name"], cost, desc]
		b.disabled = SaveStore.reputation() < cost
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = bg
		sb.set_corner_radius_all(20)
		sb.set_content_margin_all(20)
		if id == picked:
			sb.set_border_width_all(4)
			sb.border_color = INK
		b.add_theme_stylebox_override(state, sb)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(state, INK)
	b.add_theme_color_override("font_disabled_color", MUTED)
	b.pressed.connect(_on_option.bind(entry))
	return b


func _on_option(entry: Dictionary) -> void:
	var id: String = str(entry["id"])
	if not SaveStore.is_unlocked(id, int(entry["unlock"])):
		if not SaveStore.unlock(id, int(entry["unlock"])):
			return
		AudioBus.play("cash")
	if Data.has("crew", "buses", id):
		_bus = id
	else:
		_driver = id
	_refresh()
	Juice.punch(_preview if Data.has("crew", "buses", id) else _driver_art, 1.15)


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
