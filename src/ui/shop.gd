# Shop (screen 3), from Day 2: five upgrade tiles, Buy, then Back to Morning.
# Sits below the top bar inside the Route scene. Calls Shop.buy once per tap.
class_name ShopScreen
extends Control

signal back_pressed

const CREAM: Color = Color("#F6ECD9")
const INK: Color = Color("#16130F")
const MUTED: Color = Color("#7A6A58")

var shop: Shop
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
	EventBus.upgrade_bought.connect(func(_id: String) -> void: open())


func open() -> void:
	for c: Node in _box.get_children():
		c.queue_free()
	_box.add_child(_label("Shop", 80, INK))
	for u: Dictionary in Data.load_file("upgrades").get("upgrades", []):
		_box.add_child(_tile(u))
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(spacer)
	var back: Button = Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(0, 190)
	back.pressed.connect(_on_back)
	_box.add_child(back)
	visible = true


# Name and effect on the left, price button on the right: owned, affordable, too expensive.
func _tile(u: Dictionary) -> PanelContainer:
	var id: String = str(u["id"])
	var owned: bool = id in GameState.upgrades
	var tile: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color("#FFFAF0")
	sb.set_corner_radius_all(24)
	sb.set_content_margin_all(24)
	tile.add_theme_stylebox_override("panel", sb)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	tile.add_child(row)
	var text: VBoxContainer = VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	text.add_child(_label(str(u["name"]), 48, INK))
	var desc: String = str(u["desc"])
	if not owned and "used_" + id in GameState.flags:
		desc += " (used: buy another)"
	text.add_child(_label(desc, 34, MUTED))
	var buy: Button = Button.new()
	buy.custom_minimum_size = Vector2(300, 130)
	buy.add_theme_font_size_override("font_size", 44)
	if owned:
		buy.text = "Owned"
		buy.disabled = true
	else:
		buy.text = "₦%d" % int(u["price"])
		buy.disabled = not shop.can_buy(id)
		buy.pressed.connect(shop.buy.bind(id))
	row.add_child(buy)
	return tile


func _on_back() -> void:
	visible = false
	back_pressed.emit()


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
