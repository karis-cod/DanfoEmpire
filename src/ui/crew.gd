# "Your crew" (before Day 1): pick the bus and the driver for the week. Each changes how the
# week plays (data/crew.json). Locked ones cost reputation, earned at the end of each run.
# Covers the whole Route scene, top bar included; emits start_pressed, the Route scene starts the run.
class_name CrewScreen
extends Control

signal start_pressed(bus_type: String, driver: String)

const CREAM: Color = Color("#F6ECD9")
const PAPER: Color = Color("#FFFAF0")
const INK: Color = Color("#16130F")
const MUTED: Color = Ui.MUTED
const YELLOW: Color = Color("#F7C600")
const GOOD: Color = Color("#1F7A45")

var _bus: String = "classic"
var _driver: String = "sola"
var _box: VBoxContainer
var _preview: BusArt
var _driver_art: IconArt
var _rep: Label
var _sheet: Control  # tap a bus or driver: its details and Equip, in a sheet from the bottom
var _sheet_box: VBoxContainer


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
	margin.add_theme_constant_override("margin_bottom", 48 + Ui.safe(self).y)  # gesture bar
	margin.add_theme_constant_override("margin_top", 48 + Ui.safe(self).x)  # notch
	add_child(margin)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 20)
	margin.add_child(col)
	var title: Label = _label("Your crew", Ui.HEADLINE, INK)
	title.add_theme_font_override("font", Ui.display_font())
	col.add_child(title)
	_rep = _label("", 40, MUTED)
	col.add_child(_rep)
	var art: HBoxContainer = HBoxContainer.new()
	art.alignment = BoxContainer.ALIGNMENT_CENTER
	art.add_theme_constant_override("separation", 24)
	col.add_child(art)
	_preview = BusArt.new()
	_preview.art_scale = 0.38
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
	Ui.touch_scroll(scroll)
	var start: Button = Ui.button("Start the week", "", 180)
	start.add_theme_font_size_override("font_size", Ui.TITLE)
	start.pressed.connect(func() -> void:
		visible = false
		start_pressed.emit(_bus, _driver))
	col.add_child(start)
	_build_sheet()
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
	_rep.text = "Reputation: %d" % SaveStore.reputation()
	_preview.bus_id = _bus
	_driver_art.shirt = Color(str(Data.find("crew", "drivers", _driver)["shirt"]))
	_box.add_child(_label("Bus", 48, INK))
	for b: Dictionary in Data.load_file("crew")["buses"]:
		_box.add_child(_tile(b, _bus))
	_box.add_child(_label("Driver", 48, INK))
	for d: Dictionary in Data.load_file("crew")["drivers"]:
		_box.add_child(_tile(d, _driver))


# One bus or driver: art, name and a tag (Equipped, or the price if locked). Tap for details.
func _tile(entry: Dictionary, picked: String) -> Button:
	var id: String = str(entry["id"])
	var cost: int = int(entry["unlock"])
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(0, 140)
	var locked: bool = not SaveStore.is_unlocked(id, cost)
	Ui.style_button(b, YELLOW if id == picked else Ui.SAND if locked else PAPER, INK, Ui.OUTLINE)
	b.pressed.connect(_show_sheet.bind(entry))
	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 20
	row.offset_right = -24
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	row.add_child(_art(entry, 0.13, 100))
	var name_label: Label = _label(str(entry["name"]), 40, INK)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_label)
	var tag: String = "✓ Equipped" if id == picked else "Unlock · %d rep" % cost if locked else ""
	var tag_label: Label = _label(tag, 32, INK)
	tag_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	tag_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(tag_label)
	for c: Node in row.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		if locked and c != tag_label:
			(c as CanvasItem).modulate = Ui.LOCKED  # greyed; the rep price stays readable
	return b


# Small bus (in its length) or the driver in their shirt, centred in a fixed box.
func _art(entry: Dictionary, bus_scale: float, person: int) -> CenterContainer:
	var box: CenterContainer = CenterContainer.new()
	box.custom_minimum_size = Vector2(ceilf(BusArt.ART.x * bus_scale * 1.2), person)
	if entry.has("seats"):
		var bus: BusArt = BusArt.new()
		bus.bus_id = str(entry["id"])
		bus.paint_id = "yellow"
		bus.art_scale = bus_scale
		box.add_child(bus)
	else:
		var icon: IconArt = IconArt.new("driver", person)
		icon.shirt = Color(str(entry["shirt"]))
		box.add_child(icon)
	return box


# The sheet: dims the screen, a card rises from the bottom (thumb zone). Tap outside to close.
func _build_sheet() -> void:
	_sheet = ColorRect.new()
	(_sheet as ColorRect).color = Color(INK, 0.6)
	_sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sheet.visible = false
	_sheet.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			_sheet.visible = false)
	add_child(_sheet)
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", Ui.card(PAPER, 40))
	card.anchor_left = 0.0
	card.anchor_right = 1.0
	card.anchor_top = 1.0
	card.anchor_bottom = 1.0
	card.offset_left = 24
	card.offset_right = -24
	card.offset_bottom = -24 - Ui.safe(self).y
	card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_sheet.add_child(card)
	_sheet_box = VBoxContainer.new()
	_sheet_box.add_theme_constant_override("separation", 20)
	card.add_child(_sheet_box)


func _show_sheet(entry: Dictionary) -> void:
	for c: Node in _sheet_box.get_children():
		c.queue_free()
	var id: String = str(entry["id"])
	var cost: int = int(entry["unlock"])
	var unlocked: bool = SaveStore.is_unlocked(id, cost)
	var equipped: bool = id == _bus or id == _driver
	_sheet_box.add_child(_art(entry, 0.4, 200))
	var title: Label = _label(str(entry["name"]), Ui.TITLE, INK)
	title.add_theme_font_override("font", Ui.font(800))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sheet_box.add_child(title)
	var lines: Array[String] = [str(entry["desc"])]
	if entry.has("seats"):
		lines.append("%d seats · owner %s a day" % [int(entry["seats"]), Ui.naira(int(entry["delivery"]))])
	var info: Label = _label("\n".join(lines), 40, MUTED)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sheet_box.add_child(info)
	var main: Button = Ui.button("Equip", "", 160)
	main.add_theme_font_size_override("font_size", Ui.TITLE)
	if equipped:
		main.text = "✓ Equipped"
		main.disabled = true
	elif not unlocked:
		main.text = "Unlock · %d rep" % cost
		main.disabled = SaveStore.reputation() < cost
	main.pressed.connect(func() -> void:
		_sheet.visible = false
		_on_option(entry))
	_sheet_box.add_child(main)
	var close: Button = Ui.button("Close", "Flat")
	close.pressed.connect(func() -> void: _sheet.visible = false)
	_sheet_box.add_child(close)
	_sheet.visible = true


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
