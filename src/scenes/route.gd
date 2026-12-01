# Route screen: one passenger at a time, tap notes to give change, 4 to 6 stops a day.
# Calls one system function per tap; reads state from EventBus signals.
# PLACEHOLDER overlays stand in for Karris's Morning, Evening and Run end screens
# (src/ui/) until they exist; the top bar stands in for her HUD.
extends Control

const INK: Color = Color("#16130F")
const DARK: Color = Color("#221D17")
const PAPER: Color = Color("#FFFAF0")
const SAND: Color = Color("#E6D3B3")
const MUTED: Color = Color("#7A6A58")
const YELLOW: Color = Color("#F7C600")
const GOOD: Color = Color("#7BD99B")  # Good #1F7A45 lightened for the dark sheet
const BAD: Color = Color("#FF8A80")   # Bad #B3261E lightened for the dark sheet
const BAD_BAR: Color = Color("#B3261E")
const NOTE_COLOURS: Array[Color] = [Color("#0F766E"), Color("#6D28D9"), Color("#15803D"), Color("#1D4ED8")]
const TYPE_COLOURS: Dictionary = {
	"regular": Color("#7A6A58"), "student": Color("#1D4ED8"), "elder": Color("#6D28D9"),
	"big_note": Color("#15803D"), "fake_note": Color("#0F766E"),
}
const METERS: Array[String] = ["goodwill", "bus", "park"]
const METER_NAMES: Dictionary = {"goodwill": "Goodwill", "bus": "Bus", "park": "Park"}
const END_TEXT: Dictionary = {
	"broke": "Debt too deep. The bus is gone.",
	"no_goodwill": "Nobody enters your bus.",
	"bus_dead": "Bus breaks down for good.",
	"park_locked_out": "Locked out of the park.",
	"park_takeover": "The union takes over your bus.",
	"week_complete": "You survived the week!",
}

var _loop: DayLoop = DayLoop.new()
var _meters: Meters = Meters.new()
var _pax: Passengers = Passengers.new()
var _change: Change = Change.new()
var _notes: Array[int] = []
var _last_cash_delta: int = 0

var _day: Label
var _cash: Label
var _bars: Dictionary = {}
var _values: Dictionary = {}
var _stop: Label
var _bubble: Label
var _figure: ColorRect
var _type: Label
var _waiting: Label
var _patience: ProgressBar
var _paid: Label
var _due: Label
var _given: HBoxContainer
var _msg: Label
var _choice_row: HBoxContainer
var _grant: Button
var _refuse: Button
var _reject: Button
var _note_buttons: Array[Button] = []
var _overlay: ColorRect
var _overlay_box: VBoxContainer


func _ready() -> void:
	for n: Variant in Data.game()["notes"]:
		_notes.append(int(n))
	_build_ui()
	EventBus.run_started.connect(func(_s: int, _d: bool) -> void: _refresh_bar())
	EventBus.day_started.connect(func(_d: int, _r: String) -> void: _refresh_bar())
	EventBus.cash_changed.connect(_on_cash_changed)
	EventBus.meter_changed.connect(func(_m: String, _o: int, _n: int) -> void: _refresh_bar())
	EventBus.stop_started.connect(_on_stop_started)
	EventBus.passenger_arrived.connect(_on_passenger_arrived)
	EventBus.change_updated.connect(_on_change_updated)
	EventBus.passenger_served.connect(_on_served)
	EventBus.passenger_left.connect(_on_left)
	EventBus.day_ended.connect(_on_day_ended)
	EventBus.run_ended.connect(_on_run_ended)
	_new_run()


func _process(delta: float) -> void:
	_pax.tick(delta)
	if not _pax.current.is_empty():
		_patience.value = _pax.patience_left / float(_pax.current["patience"]) * _patience.max_value


func _new_run() -> void:
	_loop.start_run(false)
	# Desktop screenshots skip the Morning tap: godot ... route.tscn -- --route=yaba
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--route="):
			_start_day(arg.trim_prefix("--route="))
			return
	_show_morning()


# PLACEHOLDER Morning: pick a route to start the day.
func _show_morning() -> void:
	var buttons: Array = []
	for r: Dictionary in Data.load_file("routes")["routes"]:
		buttons.append(["%s
%s" % [r["name"], r["hint"]], _start_day.bind(str(r["id"]))])
	_show_overlay("Day %d" % GameState.day, "Where to today?", buttons)


func _start_day(route_id: String) -> void:
	_overlay.visible = false
	_loop.choose_route(route_id)


func _next_day() -> void:
	_loop.next_day()
	_show_morning()


func _on_cash_changed(old_value: int, new_value: int) -> void:
	_last_cash_delta = new_value - old_value
	_refresh_bar()


func _on_stop_started(stop_index: int, stop_count: int) -> void:
	var stops: Array = Data.find("routes", "routes", GameState.route_id)["stops"] as Array
	_stop.text = "Stop %d of %d · %s" % [stop_index + 1, stop_count, stops[stop_index]]


func _on_passenger_arrived(p: Dictionary) -> void:
	var fake: bool = bool(p["fake"])
	_bubble.text = str(p["line"])
	_figure.color = TYPE_COLOURS.get(str(p["type"]), MUTED) as Color
	_type.text = str(p["name"])
	_waiting.text = "+%d waiting" % _pax.waiting() if _pax.waiting() > 0 else ""
	# The tell: a fake note is printed "faded" and the Reject button appears.
	_paid.text = "Paid ₦%d%s · Fare ₦%d" % [int(p["paid"]), " (faded note)" if fake else "", int(p["fare"])]
	var asks: bool = int(p["discount"]) > 0 and not bool(p["decided"])
	_grant.visible = asks
	_refuse.visible = asks
	_reject.visible = fake
	_choice_row.visible = asks or fake
	_grant.text = "Grant −₦%d" % int(p["discount"])
	_msg.text = "Tap notes to give change" if GameState.day == 1 else ""
	_msg.add_theme_color_override("font_color", SAND)
	_set_taps_enabled(true)


func _on_change_updated(given: Array[int], due: int) -> void:
	var left: int = due - _change.total()
	_due.text = "Give ₦%d" % maxi(left, 0)
	for c: Node in _given.get_children():
		c.queue_free()
	for v: int in given:
		var b: Button = Button.new()
		b.text = "₦%d" % v
		_style_button(b, DARK.lightened(0.2), 44, 130)
		b.pressed.connect(_change.remove_note.bind(v))
		_given.add_child(b)


func _on_served(result: String) -> void:
	_set_taps_enabled(false)
	match result:
		"exact":
			_say("Exact change! ▲ +₦%d" % _last_cash_delta, GOOD)
		"overpaid":
			_say("Too much change! ▼ −₦%d" % (_change.total() - _change.due), BAD)
		"accepted_fake":
			_say("Fake note! ▼ −₦%d" % absi(_last_cash_delta), BAD)
		"rejected_fake":
			_say("Fake note rejected. They leave.", SAND)


func _on_left(_id: String) -> void:
	_set_taps_enabled(false)
	_say("They walked off! ▼ Goodwill", BAD)


# PLACEHOLDER Evening.
func _on_day_ended(ledger: Dictionary) -> void:
	if GameState.ended_reason != "":
		return
	var profit: int = int(ledger["earned"]) - int(ledger["spent"])
	var body: String = "%s₦%d today\nEarned ₦%d · Spent ₦%d" % [
		"+" if profit >= 0 else "−", absi(profit), int(ledger["earned"]), int(ledger["spent"])]
	_show_overlay("Day %d done" % GameState.day, body, [["Next day", _next_day]])


# PLACEHOLDER Run end.
func _on_run_ended(reason: String) -> void:
	_set_taps_enabled(false)
	_show_overlay("Run over" if reason != "week_complete" else "Week complete",
		"%s\nReached day %d with ₦%d" % [END_TEXT.get(reason, reason), GameState.day, GameState.cash],
		[["Play again", _new_run]])


func _say(text: String, color: Color) -> void:
	_msg.text = text
	_msg.add_theme_color_override("font_color", color)


func _set_taps_enabled(on: bool) -> void:
	for b: Button in _note_buttons:
		b.disabled = not on
	for b: Button in [_grant, _refuse, _reject]:
		b.disabled = not on
	for c: Node in _given.get_children():
		(c as Button).disabled = not on
	if not on:
		_patience.value = 0


func _refresh_bar() -> void:
	_day.text = "Day %d" % GameState.day
	_cash.text = "%s₦%d" % ["−" if GameState.cash < 0 else "", absi(GameState.cash)]
	_cash.add_theme_color_override("font_color", YELLOW if GameState.cash >= 0 else BAD)
	for m: String in METERS:
		var v: int = int(GameState.get(m))
		var bar: ProgressBar = _bars[m] as ProgressBar
		bar.value = v
		bar.add_theme_stylebox_override("fill", _box(BAD_BAR if v <= int(Data.game()["danger_at"]) else YELLOW, 12, 0))
		(_values[m] as Label).text = str(v)


func _show_overlay(title: String, body: String, buttons: Array) -> void:
	for c: Node in _overlay_box.get_children():
		c.queue_free()
	var t: Label = _label(title, 80, INK)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_box.add_child(t)
	var b: Label = _label(body, 48, MUTED)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_overlay_box.add_child(b)
	for entry: Array in buttons:
		var btn: Button = Button.new()
		btn.text = str(entry[0])
		_style_button(btn, YELLOW, 44, 150)
		btn.add_theme_color_override("font_color", INK)
		btn.add_theme_color_override("font_pressed_color", INK)
		btn.add_theme_color_override("font_hover_color", INK)
		btn.pressed.connect(entry[1] as Callable)
		_overlay_box.add_child(btn)
	_overlay.visible = true


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var sky: ColorRect = ColorRect.new()
	sky.color = SAND
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sky)
	_build_top_bar()
	_build_passenger_area()
	_build_sheet()
	_build_overlay()


func _build_top_bar() -> void:
	var bar: PanelContainer = PanelContainer.new()
	bar.add_theme_stylebox_override("panel", _box(INK, 0, 24))
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	add_child(bar)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	bar.add_child(col)
	var head: HBoxContainer = HBoxContainer.new()
	col.add_child(head)
	_day = _label("", 48, SAND)
	_day.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_day)
	_cash = _label("", 72, YELLOW)
	head.add_child(_cash)
	for m: String in METERS:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		col.add_child(row)
		var name_label: Label = _label(str(METER_NAMES[m]), 36, SAND)
		name_label.custom_minimum_size = Vector2(200, 0)
		row.add_child(name_label)
		var pb: ProgressBar = ProgressBar.new()
		pb.show_percentage = false
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pb.custom_minimum_size = Vector2(0, 28)
		pb.add_theme_stylebox_override("background", _box(DARK.lightened(0.15), 12, 0))
		row.add_child(pb)
		_bars[m] = pb
		var value: Label = _label("", 36, SAND)
		value.custom_minimum_size = Vector2(80, 0)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(value)
		_values[m] = value


func _build_passenger_area() -> void:
	var area: VBoxContainer = VBoxContainer.new()
	area.anchor_right = 1.0
	area.anchor_top = 0.16
	area.anchor_bottom = 0.4
	area.alignment = BoxContainer.ALIGNMENT_CENTER
	area.add_theme_constant_override("separation", 16)
	add_child(area)
	_stop = _label("", 44, INK)
	_stop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	area.add_child(_stop)
	var bubble: PanelContainer = PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _box(PAPER, 32, 16))
	bubble.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	area.add_child(bubble)
	_bubble = _label("", 44, INK)
	bubble.add_child(_bubble)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 32)
	area.add_child(row)
	var person: VBoxContainer = VBoxContainer.new()
	row.add_child(person)
	_figure = ColorRect.new()
	_figure.custom_minimum_size = Vector2(130, 160)
	person.add_child(_figure)
	_type = _label("", 32, INK)
	_type.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	person.add_child(_type)
	_waiting = _label("", 36, MUTED)
	row.add_child(_waiting)


func _build_sheet() -> void:
	var sheet: PanelContainer = PanelContainer.new()
	sheet.add_theme_stylebox_override("panel", _box(DARK, 48, 24))
	sheet.anchor_right = 1.0
	sheet.anchor_top = 0.4
	sheet.anchor_bottom = 1.0
	add_child(sheet)
	var margin: MarginContainer = MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	sheet.add_child(margin)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	margin.add_child(box)

	_patience = ProgressBar.new()
	_patience.show_percentage = false
	_patience.custom_minimum_size = Vector2(0, 20)
	_patience.add_theme_stylebox_override("background", _box(DARK.lightened(0.15), 10, 0))
	_patience.add_theme_stylebox_override("fill", _box(SAND, 10, 0))
	box.add_child(_patience)
	_paid = _label("", 44, SAND)
	_paid.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_paid)
	_due = _label("", 120, YELLOW)
	_due.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_due)
	_given = HBoxContainer.new()
	_given.alignment = BoxContainer.ALIGNMENT_CENTER
	_given.custom_minimum_size = Vector2(0, 130)
	_given.add_theme_constant_override("separation", 16)
	box.add_child(_given)
	_msg = _label("", 48, SAND)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_msg)

	_choice_row = HBoxContainer.new()
	_choice_row.visible = false
	_choice_row.add_theme_constant_override("separation", 24)
	box.add_child(_choice_row)
	_grant = _choice_button("Grant", Color("#1F7A45"), _pax.grant_discount)
	_refuse = _choice_button("Refuse", Color("#B3261E"), _pax.refuse_discount)
	_reject = _choice_button("Reject note", Color("#B3261E"), _change.reject_note)

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	for i: int in _notes.size():
		var b: Button = Button.new()
		b.text = "₦%d" % _notes[i]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(b, NOTE_COLOURS[i % NOTE_COLOURS.size()], 56, 190)
		b.pressed.connect(_change.add_note.bind(_notes[i]))
		row.add_child(b)
		_note_buttons.append(b)


func _choice_button(text: String, color: Color, action: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(b, color, 48, 130)
	b.pressed.connect(action)
	_choice_row.add_child(b)
	return b


func _build_overlay() -> void:
	_overlay = ColorRect.new()
	_overlay.color = Color(INK, 0.85)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	add_child(_overlay)
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _box(PAPER, 48, 48))
	card.anchor_left = 0.06
	card.anchor_right = 0.94
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	_overlay.add_child(card)
	_overlay_box = VBoxContainer.new()
	_overlay_box.add_theme_constant_override("separation", 32)
	card.add_child(_overlay_box)


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _box(color: Color, radius: int, pad: int = 24) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb


func _style_button(b: Button, color: Color, font_size: int, height: int) -> void:
	b.custom_minimum_size = Vector2(b.custom_minimum_size.x, height)
	b.add_theme_stylebox_override("normal", _box(color, 24))
	b.add_theme_stylebox_override("hover", _box(color, 24))
	b.add_theme_stylebox_override("pressed", _box(color.darkened(0.25), 24))
	b.add_theme_stylebox_override("disabled", _box(color.darkened(0.5), 24))
	b.add_theme_font_size_override("font_size", font_size)
