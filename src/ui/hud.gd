# Top bar for screens 2 to 6: day, fuel gauge, cash, and Goodwill / Bus / Park rows (name, bar, number).
# Reads GameState and updates from EventBus signals; never writes state.
class_name Hud
extends PanelContainer

signal pause_pressed  # the pause button, first in the bar

const INK: Color = Color("#16130F")
const SAND: Color = Color("#E6D3B3")
const YELLOW: Color = Color("#F7C600")
const BAD: Color = Color("#B3261E")
const BAD_TEXT: Color = Ui.BAD_LIGHT
const GOOD_TEXT: Color = Ui.GOOD_LIGHT
const METERS: Array[String] = ["goodwill", "bus", "park"]
const METER_NAMES: Dictionary = {"goodwill": "Goodwill", "bus": "Bus", "park": "Park"}

var _day: Label
var _cash: Label
var _bars: Dictionary = {}
var _values: Dictionary = {}
var _rows: Dictionary = {}
var _pulses: Dictionary = {}  # meter -> Tween blinking its bar while in danger
var _fuel_bar: ProgressBar
var _fuel_value: Label
var _pause: Button  # only on the road (route or card): not between days, not after the run


func _ready() -> void:
	_build()
	EventBus.run_started.connect(func(_s: int, _d: bool) -> void: refresh())
	EventBus.day_started.connect(func(_d: int, _r: String) -> void: refresh())
	EventBus.cash_changed.connect(_on_cash_changed)
	EventBus.meter_changed.connect(_on_meter_changed)
	EventBus.run_ended.connect(func(_r: String) -> void: refresh())
	EventBus.day_ended.connect(func(_l: Dictionary) -> void: refresh())  # Evening: no pause button
	EventBus.stop_started.connect(func(_i: int, _n: int) -> void: refresh())  # the drive burnt fuel
	EventBus.fuel_ran_out.connect(func(_cost: int) -> void: refresh())
	refresh()


# Cash: the number punches and a +₦ / −₦ pops up under it.
func _on_cash_changed(old_value: int, new_value: int) -> void:
	refresh()
	var d: int = new_value - old_value
	Juice.punch(_cash)
	Juice.pop(self, ("+" if d > 0 else "") + Ui.naira(d), GOOD_TEXT if d > 0 else BAD_TEXT,
		_cash.global_position + Vector2(0, _cash.size.y))


# Meters: the row flashes, a loss also shakes it, and the change pops beside the number.
func _on_meter_changed(meter: String, old_value: int, new_value: int) -> void:
	refresh()
	var d: int = new_value - old_value
	if d == 0:
		return
	var row: Control = _rows[meter] as Control
	Juice.flash(row, GOOD_TEXT if d > 0 else BAD_TEXT)
	if d < 0:
		Juice.shake(row)
	var value: Label = _values[meter] as Label
	Juice.pop(self, "%s%d" % ["▲ +" if d > 0 else "▼ −", absi(d)], GOOD_TEXT if d > 0 else BAD_TEXT,
		value.global_position + Vector2(-value.size.x * 2, 0), 40)


func refresh() -> void:
	# Invisible and untappable rather than hidden, so the day chip never jumps sideways.
	var on_road: bool = GameState.ended_reason == "" and GameState.phase in ["route", "card"]
	_pause.disabled = not on_road
	_pause.modulate.a = 1.0 if on_road else 0.0
	_day.text = "DAY %d/%d" % [GameState.day, int(Data.game()["days_in_week"])]
	_cash.text = Ui.naira(GameState.cash)
	_cash.add_theme_color_override("font_color", YELLOW if GameState.cash >= 0 else BAD_TEXT)
	var danger: int = int(Data.game()["danger_at"])
	for m: String in METERS:
		var v: int = int(GameState.get(m))
		var bar: ProgressBar = _bars[m] as ProgressBar
		bar.create_tween().tween_property(bar, "value", float(v), 0.3).set_ease(Tween.EASE_OUT)
		bar.add_theme_stylebox_override("fill", _fill(BAD_TEXT if v <= danger else YELLOW))
		(_values[m] as Label).text = str(v)
		_set_pulse(m, bar, v <= danger)
	# Fuel: red and pulsing when the tank cannot cover one leg of today's route.
	var low: bool = GameState.route_id != "" and GameState.fuel < DayLoop.fuel_need(GameState.route_id)
	_fuel_bar.create_tween().tween_property(_fuel_bar, "value", float(GameState.fuel), 0.3).set_ease(Tween.EASE_OUT)
	_fuel_bar.add_theme_stylebox_override("fill", _fill(BAD_TEXT if low else YELLOW))
	_fuel_value.text = str(GameState.fuel)
	_fuel_value.add_theme_color_override("font_color", BAD_TEXT if low else SAND)
	_set_pulse("fuel", _fuel_bar, low)


func _set_pulse(meter: String, bar: ProgressBar, on: bool) -> void:
	if on and not _pulses.has(meter):
		_pulses[meter] = Juice.pulse(bar)
	elif not on and _pulses.has(meter):
		(_pulses[meter] as Tween).kill()
		_pulses.erase(meter)
		bar.modulate.a = 1.0


# Ink bar: day chip, fuel gauge and cash (bold, yellow) on top; the three meters side by side,
# each icon + name + number over its bar. Fixed height (Ui.HUD_H) below the notch.
func _build() -> void:
	var bg: StyleBoxFlat = Ui.box(INK, 0, 0, 0, 0)
	bg.content_margin_left = Ui.GUTTER / 2.0
	bg.content_margin_right = Ui.GUTTER / 2.0
	bg.content_margin_top = 16 + Ui.safe(self).x
	bg.content_margin_bottom = 12
	add_theme_stylebox_override("panel", bg)
	custom_minimum_size.y = Ui.HUD_H + Ui.safe(self).x
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	add_child(col)
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	col.add_child(head)
	_pause = Ui.button("II", "", Ui.TAP)  # two bars: the pause sign
	_pause.custom_minimum_size.x = Ui.TAP
	Ui.style_button(_pause, INK.lightened(0.15), SAND)
	_pause.add_theme_font_override("font", Ui.font(800))
	_pause.add_theme_font_size_override("font_size", Ui.TITLE - 8)
	_pause.pressed.connect(func() -> void: pause_pressed.emit())
	head.add_child(_pause)
	var chip: PanelContainer = PanelContainer.new()
	chip.add_theme_stylebox_override("panel", Ui.box(YELLOW, 12, 0, 0, 10))
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(chip)
	_day = _label(Ui.LABEL)
	_day.add_theme_color_override("font_color", INK)
	_day.add_theme_font_override("font", Ui.font(800))
	chip.add_child(_day)
	_add_fuel(head)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(gap)
	_cash = _label(80)
	_cash.add_theme_font_override("font", Ui.font(800))  # numbers must read at a glance
	head.add_child(_cash)
	var meters: HBoxContainer = HBoxContainer.new()
	meters.add_theme_constant_override("separation", 24)
	col.add_child(meters)
	for m: String in METERS:
		var box: VBoxContainer = VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_constant_override("separation", 6)
		meters.add_child(box)
		_rows[m] = box
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		box.add_child(row)
		var icon: IconArt = IconArt.new(m, 44)
		icon.tint = BAD_TEXT if m == "goodwill" else YELLOW  # never colour alone: name and number beside it
		row.add_child(icon)
		var name_label: Label = _label(Ui.CAPTION - 4)
		name_label.text = str(METER_NAMES[m])
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.clip_text = true
		row.add_child(name_label)
		var value: Label = _label(Ui.LABEL)
		value.add_theme_font_override("font", Ui.font(800))
		row.add_child(value)
		_values[m] = value
		var bar: ProgressBar = ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 22)
		box.add_child(bar)
		_bars[m] = bar


# Fuel can icon, a short bar (0 to the tank size) and the number.
func _add_fuel(head: HBoxContainer) -> void:
	var fuel: HBoxContainer = HBoxContainer.new()
	fuel.add_theme_constant_override("separation", 8)
	fuel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var gap: Control = Control.new()  # space after the day chip
	gap.custom_minimum_size.x = 16
	head.add_child(gap)
	head.add_child(fuel)
	var icon: IconArt = IconArt.new("fuel", 44)
	icon.tint = YELLOW
	fuel.add_child(icon)
	_fuel_bar = ProgressBar.new()
	_fuel_bar.show_percentage = false
	_fuel_bar.max_value = int((Data.game()["fuel"] as Dictionary)["tank"])
	_fuel_bar.custom_minimum_size = Vector2(160, 22)
	_fuel_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fuel.add_child(_fuel_bar)
	_fuel_value = _label(Ui.LABEL)
	_fuel_value.add_theme_font_override("font", Ui.font(800))
	fuel.add_child(_fuel_value)


func _label(size: int) -> Label:
	var l: Label = Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", SAND)
	return l


func _fill(color: Color) -> StyleBoxFlat:
	return Ui.box(color, 11, 0, 0, 0)
