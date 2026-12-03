# Shop (screen 3), from Day 2: five upgrades with 3 levels each, and paint jobs for the bus.
# Each tile shows the level (pips), what it does now and what the next level does.
# Buying punches the tile and pops "LEVEL 2!". Sits below the top bar inside the Route scene.
# Calls Shop.buy / Shop.paint once per tap.
class_name ShopScreen
extends Control

signal back_pressed

const CREAM: Color = Color("#F6ECD9")
const PAPER: Color = Color("#FFFAF0")
const INK: Color = Color("#16130F")
const MUTED: Color = Ui.MUTED
const YELLOW: Color = Color("#F7C600")
const GOOD: Color = Color("#1F7A45")

var shop: Shop
var _box: VBoxContainer
var _bus: BusArt
var _tiles: Dictionary = {}   # upgrade or paint id -> its tile, for the buy animation


func _ready() -> void:
	Ui.below_hud(self)
	var bg: ColorRect = ColorRect.new()
	bg.color = CREAM
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	margin.add_theme_constant_override("margin_bottom", 40 + Ui.safe(self).y)  # gesture bar
	add_child(margin)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	margin.add_child(col)
	var head: HBoxContainer = HBoxContainer.new()
	col.add_child(head)
	var title: Label = _label("Shop", Ui.HEADLINE, INK)
	title.add_theme_font_override("font", Ui.display_font())
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_bus = BusArt.new()
	_bus.art_scale = 0.26
	head.add_child(_bus)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 16)
	scroll.add_child(_box)
	Ui.touch_scroll(scroll)
	var back: Button = Ui.button("Back", "Secondary", 160)
	back.pressed.connect(_on_back)
	col.add_child(back)
	visible = false
	EventBus.upgrade_bought.connect(_on_bought)


func open() -> void:
	for c: Node in _box.get_children():
		c.queue_free()
	_tiles = {}
	_bus.bus_id = ""  # the run's bus and paint
	_bus.queue_redraw()
	_box.add_child(_service_tile())
	for u: Dictionary in Data.load_file("upgrades").get("upgrades", []):
		_box.add_child(_tile(u))
	_box.add_child(_label("Paint job (one at a time)", 48, INK))
	var paints: GridContainer = GridContainer.new()
	paints.columns = 2
	paints.add_theme_constant_override("h_separation", 16)
	paints.add_theme_constant_override("v_separation", 16)
	for p: Dictionary in Data.load_file("upgrades").get("paints", []):
		paints.add_child(_paint(p))
	_box.add_child(paints)
	visible = true


# Full service (game.json "service"): Bus up, once a day. Same layout as an upgrade tile.
func _service_tile() -> PanelContainer:
	var cfg: Dictionary = Data.game()["service"] as Dictionary
	var tile: PanelContainer = _panel(PAPER)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	tile.add_child(row)
	row.add_child(IconArt.new("breakdown", 110))
	var text: VBoxContainer = VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(text)
	text.add_child(_label("Full service", 44, INK))
	var done: bool = int(GameState.bought_today.get("service", 0)) > 0
	text.add_child(_label("Serviced today" if done else "Bus +%d · once a day" % int(cfg["bus"]), 32, GOOD if done else MUTED))
	var buy: Button = Button.new()
	buy.custom_minimum_size = Vector2(230, 130)
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.add_theme_font_size_override("font_size", 40)
	buy.text = "✓" if done else Ui.naira(int(cfg["price"]))
	buy.disabled = not shop.can_service()
	buy.pressed.connect(func() -> void:
		if shop.service():
			AudioBus.play("cash")
			open()
			Juice.punch(_bus, 1.2))
	row.add_child(buy)
	if buy.disabled and not done:
		_lock(tile, row, buy)
	return tile


# Icon, name with level pips, Now / Next lines, and the price button (or MAX).
func _tile(u: Dictionary) -> PanelContainer:
	var id: String = str(u["id"])
	var levels: Array = u["levels"] as Array
	var level: int = GameState.upgrade_level(id)
	var tile: PanelContainer = _panel(PAPER)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	tile.add_child(row)
	row.add_child(IconArt.new(str(u["icon"]), 110))
	var text: VBoxContainer = VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 4)
	row.add_child(text)
	var name_row: HBoxContainer = HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	text.add_child(name_row)
	var name_label: Label = _label(str(u["name"]), 44, INK)
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF  # wrapping in a row squeezes it to one letter wide
	name_row.add_child(name_label)
	for i: int in levels.size():  # level pips: filled up to the level owned
		var pip: Panel = Panel.new()
		pip.custom_minimum_size = Vector2(26, 26)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.add_theme_stylebox_override("panel", _round(GOOD if i < level else CREAM.darkened(0.15), 13))
		name_row.add_child(pip)
	# One line only: what the next level gives (or, at MAX, what you have). Too much text tires.
	if level < levels.size():
		text.add_child(_label(("Next: " if level > 0 else "") + str((levels[level] as Dictionary)["desc"]), 32, MUTED))
	else:
		text.add_child(_label(str((levels[level - 1] as Dictionary)["desc"]), 32, GOOD))
	var buy: Button = Button.new()
	buy.custom_minimum_size = Vector2(230, 130)
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.add_theme_font_size_override("font_size", 40)
	if level >= levels.size():
		buy.text = "MAX"
		buy.disabled = true
	else:
		buy.text = Ui.naira(shop.next_price(id))
		buy.disabled = not shop.can_buy(id)
		buy.pressed.connect(shop.buy.bind(id))
	row.add_child(buy)
	_tiles[id] = tile
	if buy.disabled and level < levels.size():
		_lock(tile, row, buy)
	return tile


# A paint swatch: colour, name, what it does, price; the current one says "On your bus".
func _paint(p: Dictionary) -> Button:
	var id: String = str(p["id"])
	var b: Button = Button.new()
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(0, 190)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 30)
	var price: int = int(p["price"])
	var tag: String = "On your bus" if id == GameState.paint else ("Free" if price == 0 else Ui.naira(price))
	b.text = "%s\n%s\n%s" % [p["name"], p["desc"], tag]
	var body: Color = Color(str(p["body"]))
	var text_color: Color = INK if body.get_luminance() > 0.5 else PAPER
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb: StyleBoxFlat = _round(body, 20)
		sb.set_content_margin_all(14)
		sb.set_border_width_all(6 if id == GameState.paint else 2)
		sb.border_color = Color(str(p["stripe"]))
		b.add_theme_stylebox_override(state, sb)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(state, text_color)
	b.disabled = not shop.can_paint(id)
	if id != GameState.paint and b.disabled:
		b.modulate = Ui.LOCKED  # cannot afford it yet: greyed, the price still shows
	b.pressed.connect(shop.paint.bind(id))
	_tiles["paint_" + id] = b
	return b


# Rebuild, then celebrate on the new tile once it has a size.
func _on_bought(id: String) -> void:
	if not visible:
		return
	open()
	var wait: Tween = create_tween()
	wait.tween_interval(0.05)
	wait.tween_callback(_celebrate.bind(id))


func _celebrate(id: String) -> void:
	var tile: Control = _tiles.get(id) as Control
	if tile == null:
		return
	Juice.punch(tile, 1.08)
	Juice.flash(tile, YELLOW)
	var text: String = "Fresh paint!" if id.begins_with("paint_") else "LEVEL %d!" % GameState.upgrade_level(id)
	if id == "spare_tyre":
		text = "%d spare tyre%s" % [GameState.upgrade_level(id), "" if GameState.upgrade_level(id) == 1 else "s"]
	Juice.pop(self, text, GOOD, tile.global_position + Vector2(tile.size.x * 0.3, 0), 72)
	Juice.punch(_bus, 1.2)


func _on_back() -> void:
	visible = false
	back_pressed.emit()


# Cannot buy it yet: grey tile, faded icon and name; the price on the button stays readable.
func _lock(tile: PanelContainer, row: HBoxContainer, buy: Button) -> void:
	var sb: StyleBoxFlat = (tile.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
	sb.bg_color = Ui.SAND
	tile.add_theme_stylebox_override("panel", sb)
	for c: Node in row.get_children():
		if c != buy:
			(c as CanvasItem).modulate = Ui.LOCKED


func _panel(color: Color) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = Ui.card(color, 24)
	sb.set_content_margin_all(20)
	p.add_theme_stylebox_override("panel", sb)
	return p


func _round(color: Color, radius: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	return sb


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
