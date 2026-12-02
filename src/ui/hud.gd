# Top bar for screens 2 to 6: day, cash, and Goodwill / Bus / Park rows (name, bar, number).
# Reads GameState and updates from EventBus signals; never writes state.
class_name Hud
extends PanelContainer

const INK: Color = Color("#16130F")
const SAND: Color = Color("#E6D3B3")
const YELLOW: Color = Color("#F7C600")
const BAD: Color = Color("#B3261E")
const BAD_TEXT: Color = Color("#FF8A80")  # Bad lightened: readable on Ink
const GOOD_TEXT: Color = Color("#7BD99B")  # Good lightened: readable on Ink
const METERS: Array[String] = ["goodwill", "bus", "park"]
const METER_NAMES: Dictionary = {"goodwill": "Goodwill", "bus": "Bus", "park": "Park"}

var _day: Label
var _cash: Label
var _bars: Dictionary = {}
var _values: Dictionary = {}
var _rows: Dictionary = {}
var _pulses: Dictionary = {}  # meter -> Tween blinking its bar while in danger


func _ready() -> void:
	_build()
	EventBus.run_started.connect(func(_s: int, _d: bool) -> void: refresh())
	EventBus.day_started.connect(func(_d: int, _r: String) -> void: refresh())
	EventBus.cash_changed.connect(_on_cash_changed)
	EventBus.meter_changed.connect(_on_meter_changed)
	refresh()


# Cash: the number punches and a +₦ / −₦ pops up under it.
func _on_cash_changed(old_value: int, new_value: int) -> void:
	refresh()
	var d: int = new_value - old_value
	Juice.punch(_cash)
	Juice.pop(self, "%s₦%d" % ["+" if d > 0 else "−", absi(d)], GOOD_TEXT if d > 0 else BAD_TEXT,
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
	_day.text = "Day %d" % GameState.day
	_cash.text = "%s₦%d" % ["−" if GameState.cash < 0 else "", absi(GameState.cash)]
	_cash.add_theme_color_override("font_color", YELLOW if GameState.cash >= 0 else BAD_TEXT)
	var danger: int = int(Data.game()["danger_at"])
	for m: String in METERS:
		var v: int = int(GameState.get(m))
		var bar: ProgressBar = _bars[m] as ProgressBar
		bar.create_tween().tween_property(bar, "value", float(v), 0.3).set_ease(Tween.EASE_OUT)
		bar.add_theme_stylebox_override("fill", _fill(BAD if v <= danger else YELLOW))
		(_values[m] as Label).text = str(v)
		_set_pulse(m, bar, v <= danger)


func _set_pulse(meter: String, bar: ProgressBar, on: bool) -> void:
	if on and not _pulses.has(meter):
		_pulses[meter] = Juice.pulse(bar)
	elif not on and _pulses.has(meter):
		(_pulses[meter] as Tween).kill()
		_pulses.erase(meter)
		bar.modulate.a = 1.0


func _build() -> void:
	var bg: StyleBoxFlat = StyleBoxFlat.new()
	bg.bg_color = INK
	bg.set_content_margin_all(24)
	add_theme_stylebox_override("panel", bg)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	add_child(col)
	var head: HBoxContainer = HBoxContainer.new()
	col.add_child(head)
	_day = _label(48)
	_day.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_day)
	_cash = _label(72)
	head.add_child(_cash)
	for m: String in METERS:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		col.add_child(row)
		_rows[m] = row
		row.add_child(IconArt.new(m, 48))
		var name_label: Label = _label(36)
		name_label.text = str(METER_NAMES[m])
		name_label.custom_minimum_size = Vector2(180, 0)
		row.add_child(name_label)
		var bar: ProgressBar = ProgressBar.new()
		bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.custom_minimum_size = Vector2(0, 28)
		row.add_child(bar)
		_bars[m] = bar
		var value: Label = _label(36)
		value.custom_minimum_size = Vector2(80, 0)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(value)
		_values[m] = value


func _label(size: int) -> Label:
	var l: Label = Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", SAND)
	return l


func _fill(color: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(12)
	return sb
