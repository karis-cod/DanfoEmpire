# Morning (screen 2): "Where to today?" and one button per route. Tapping a route starts the day.
# Sits below the top bar inside the Route scene, so the systems keep running between screens.
class_name Morning
extends Control

signal shop_pressed

const CREAM: Color = Color("#F6ECD9")
const INK: Color = Color("#16130F")
const MUTED: Color = Color("#7A6A58")
const BAD: Color = Color("#B3261E")

var loop: DayLoop
var _box: VBoxContainer
var _fill: int = 0      # tank level to fill up to (slider)
var _fill_day: int = -1  # the day _fill was set for: each morning starts again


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
	if GameState.day >= int(Data.game()["shop_from_day"]):
		# Secondary action: smaller and paper-coloured, above the route buttons.
		var shop: Button = Button.new()
		shop.text = "Shop"
		shop.custom_minimum_size = Vector2(420, 130)
		shop.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		shop.add_theme_font_size_override("font_size", 44)
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = Color("#FFFAF0")
		sb.border_color = INK
		sb.set_border_width_all(4)
		sb.set_corner_radius_all(24)
		for state: String in ["normal", "hover"]:
			shop.add_theme_stylebox_override(state, sb)
		shop.pressed.connect(func() -> void:
			visible = false
			shop_pressed.emit())
		_box.add_child(shop)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(spacer)
	_add_fuel()
	for id: String in GameState.routes_today:
		var r: Dictionary = Data.find("routes", "routes", id)
		var b: Button = Button.new()
		var need: int = loop.fuel_need(id) * (r["stops"] as Array).size()
		b.text = "%s · needs %d fuel\n%s" % [r["name"], need, r["hint"]]
		b.add_theme_font_size_override("font_size", 48)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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


# Fuel price today and the tank as a slider: drag (or tap) to the level to fill up to.
# Starts at enough for the longest route today; never below the tank (fuel is not sold
# back) or past what the cash buys.
@warning_ignore("integer_division")
func _add_fuel() -> void:
	var tank: int = int((Data.game()["fuel"] as Dictionary)["tank"])
	var price: int = maxi(GameState.fuel_price, 1)
	var most: int = mini(tank, GameState.fuel + maxi(GameState.cash, 0) / price)
	if _fill_day != GameState.day:  # new morning: enough for the longest route offered today
		_fill_day = GameState.day
		_fill = 0
		for id: String in GameState.routes_today:
			_fill = maxi(_fill, loop.fuel_need(id) * (Data.find("routes", "routes", id)["stops"] as Array).size())
		_fill = mini(maxi(_fill, GameState.fuel), tank)
	_fill = clampi(_fill, GameState.fuel, most)
	var info: Label = _label("", 40, INK)
	_box.add_child(info)
	var slider: HSlider = HSlider.new()
	slider.min_value = 0
	slider.max_value = tank
	slider.step = 1
	slider.value = _fill
	slider.editable = most > GameState.fuel
	slider.custom_minimum_size = Vector2(0, 126)  # touch target
	slider.add_theme_stylebox_override("slider", _bar(CREAM.darkened(0.2)))
	for state: String in ["grabber_area", "grabber_area_highlight"]:
		slider.add_theme_stylebox_override(state, _bar(Color("#F7C600")))
	var knob: ImageTexture = _knob()
	for state: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		slider.add_theme_icon_override(state, knob)
	var show: Callable = func(value: float) -> void:
		_fill = clampi(int(value), GameState.fuel, most)
		if int(slider.value) != _fill:
			slider.set_value_no_signal(_fill)  # cannot go below the tank or past the cash
		var cost: int = (_fill - GameState.fuel) * price
		info.text = "Fuel: tank %d → %d  ·  ₦%d  (₦%d a unit)" % [GameState.fuel, _fill, cost, price]
	slider.value_changed.connect(show)
	show.call(slider.value)
	_box.add_child(slider)


func _bar(color: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(20)
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	return sb


# A big round grabber: the default one is far too small for a thumb.
func _knob() -> ImageTexture:
	var size: int = 84
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var r: float = size / 2.0
	for x: int in size:
		for y: int in size:
			var d: float = Vector2(x + 0.5 - r, y + 0.5 - r).length()
			if d <= r:
				img.set_pixel(x, y, INK if d > r - 8 else Color("#FFFAF0"))
	return ImageTexture.create_from_image(img)


func _pick(route_id: String) -> void:
	visible = false
	loop.choose_route(route_id, _fill)


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
