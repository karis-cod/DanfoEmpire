# Morning (screen 2): "Where to today?" and one button per route. Tapping a route starts the day.
# Sits below the top bar inside the Route scene, so the systems keep running between screens.
class_name Morning
extends Control

signal shop_pressed

const CREAM: Color = Color("#F6ECD9")
const INK: Color = Color("#16130F")
const MUTED: Color = Ui.MUTED
const BAD: Color = Color("#B3261E")

var loop: DayLoop
var _box: VBoxContainer
var _fill: int = 0      # tank level to fill up to (slider)
var _fill_day: int = -1  # the day _fill was set for: each morning starts again


func _ready() -> void:
	Ui.below_hud(self)
	var bg: ColorRect = ColorRect.new()
	bg.color = CREAM
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	margin.add_theme_constant_override("margin_bottom", 48 + Ui.safe(self).y)  # gesture bar
	add_child(margin)
	# Scrolls on short phones; on tall ones the spacer still pushes the routes to the thumb.
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 24)
	scroll.add_child(_box)
	Ui.touch_scroll(scroll)
	visible = false


func show_day() -> void:
	for c: Node in _box.get_children():
		c.queue_free()
	var bus: BusArt = BusArt.new()
	bus.art_scale = 0.5
	_box.add_child(bus)
	var day: Label = _label("Day %d" % GameState.day, Ui.HEADLINE, INK)
	day.add_theme_font_override("font", Ui.display_font())
	_box.add_child(day)
	_box.add_child(_label("Where to today?", 52, MUTED))
	_box.add_child(_weather_chip())
	var note: String = _status()
	if note != "":
		_box.add_child(_label(note, 44, BAD))
	if GameState.day >= int(Data.game()["shop_from_day"]):
		# Secondary actions: smaller and paper-coloured, above the route buttons.
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 24)
		_box.add_child(row)
		var shop: Button = Ui.button("Shop", "Secondary")
		shop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		shop.pressed.connect(func() -> void:
			visible = false
			shop_pressed.emit())
		row.add_child(shop)
		# The mechanic: once a day, Bus up for cash (game.json "repair").
		var cfg: Dictionary = Data.game()["repair"] as Dictionary
		var fix: Button = Ui.button("Repair %s · Bus +%d" % [Ui.naira(int(cfg["price"])), int(cfg["bus"])], "Secondary")
		fix.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fix.add_theme_font_size_override("font_size", Ui.LABEL)
		if int(GameState.bought_today.get("repair", 0)) > 0:
			fix.text = "✓ Repaired today"
		fix.disabled = not DayLoop.can_repair()
		fix.pressed.connect(func() -> void:
			if loop.repair():
				show_day())
		row.add_child(fix)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(spacer)
	_add_fuel()
	for id: String in GameState.routes_today:
		_box.add_child(_route_button(id))
	visible = true


# A destination: its name, then fuel needed, fare and crowd as icons with numbers.
func _route_button(id: String) -> Button:
	var r: Dictionary = Data.find("routes", "routes", id)
	var b: Button = Button.new()
	b.theme_type_variation = "Choice"  # three equal choices; each one starts the day
	b.custom_minimum_size = Vector2(0, 190)
	b.set_meta("route", id)  # the demo autopilot finds it by this
	b.pressed.connect(_pick.bind(id))
	var col: VBoxContainer = VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	col.add_child(_label(str(r["name"]), Ui.BODY + 8, INK))
	var row: HBoxContainer = _row(56)
	col.add_child(row)
	row.add_child(IconArt.chip("fuel", str(DayLoop.fuel_need(id) * (r["stops"] as Array).size())))
	row.add_child(IconArt.chip("tout", "₦%d–%d" % [int(r["fare"][0]), int(r["fare"][1])]))
	row.add_child(IconArt.chip("crowd", "%d–%d" % [int(r["crowd"][0]), int(r["crowd"][1])]))
	return b


func _row(gap: int) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", gap)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row


# Today's condition: icon and name, then each effect as an icon with its value.
func _weather_chip() -> PanelContainer:
	var w: Dictionary = Data.find("game", "weather", GameState.weather)
	var chip: PanelContainer = PanelContainer.new()
	chip.add_theme_stylebox_override("panel", Ui.box(Color("#FFFAF0"), 20, 0, Ui.OUTLINE, 16))
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var row: HBoxContainer = _row(36)
	chip.add_child(row)
	row.add_child(IconArt.chip(str(w.get("icon", "")), str(w.get("name", ""))))
	for effect: Array in w.get("chips", []):
		row.add_child(IconArt.chip(str(effect[0]), str(effect[1])))
	return chip


# One warning line at most: debt first, then the last day.
func _status() -> String:
	if GameState.cash < 0:
		return "In debt: %s. Limit %s." % [Ui.naira(GameState.cash), Ui.naira(int(Data.game()["debt_limit"]))]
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
			_fill = maxi(_fill, DayLoop.fuel_need(id) * (Data.find("routes", "routes", id)["stops"] as Array).size())
		_fill = mini(maxi(_fill, GameState.fuel), tank)
	_fill = clampi(_fill, GameState.fuel, most)
	var info: HBoxContainer = _row(56)
	var level: HBoxContainer = IconArt.chip("fuel", "", 48)
	var bill: HBoxContainer = IconArt.chip("cashbox", "", 48)
	info.add_child(level)
	info.add_child(bill)
	_box.add_child(info)
	var slider: HSlider = HSlider.new()
	slider.min_value = 0
	slider.max_value = tank
	slider.step = 1
	slider.value = _fill
	slider.editable = most > GameState.fuel
	slider.custom_minimum_size = Vector2(0, 126)  # touch target
	var knob: ImageTexture = _knob()
	for state: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		slider.add_theme_icon_override(state, knob)
	var show: Callable = func(value: float) -> void:
		_fill = clampi(int(value), GameState.fuel, most)
		if int(slider.value) != _fill:
			slider.set_value_no_signal(_fill)  # cannot go below the tank or past the cash
		var cost: int = (_fill - GameState.fuel) * price
		(level.get_child(1) as Label).text = "%d → %d" % [GameState.fuel, _fill]
		(bill.get_child(1) as Label).text = Ui.naira(cost)
	slider.value_changed.connect(show)
	show.call(slider.value)
	_box.add_child(slider)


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
