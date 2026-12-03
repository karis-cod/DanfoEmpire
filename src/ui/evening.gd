# Evening (screen 6): the day's profit, earned and spent, meter changes, then Next day.
# Sits below the top bar inside the Route scene. Not shown when the day ended the run.
class_name Evening
extends Control

signal next_pressed

const DARK: Color = Color("#221D17")
const SAND: Color = Color("#E6D3B3")
const GOOD: Color = Ui.GOOD_LIGHT  # gains on the dark background
const BAD: Color = Ui.BAD_LIGHT    # losses on the dark background
const METERS: Array[String] = ["goodwill", "bus", "park"]
const METER_NAMES: Dictionary = {"goodwill": "Goodwill", "bus": "Bus", "park": "Park"}
const LEDGER_NAMES: Dictionary = {"fares": "Fares", "change_lost": "Wrong change", "fuel": "Fuel",
	"roadside_fuel": "Roadside fuel", "cards": "Event cards", "delivery": "Owner's delivery"}

var loop: DayLoop
var _box: VBoxContainer


func _ready() -> void:
	Ui.below_hud(self)
	var bg: ColorRect = ColorRect.new()
	bg.color = DARK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	margin.add_theme_constant_override("margin_bottom", 48 + Ui.safe(self).y)  # gesture bar
	add_child(margin)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 24)
	margin.add_child(_box)
	visible = false
	EventBus.day_ended.connect(_on_day_ended)


func _on_day_ended(ledger: Dictionary) -> void:
	if GameState.ended_reason != "":
		return
	for c: Node in _box.get_children():
		c.queue_free()
	var profit: int = int(ledger["earned"]) - int(ledger["spent"])
	_box.add_child(_label("Day %d done" % GameState.day, 64, SAND))
	var headline: Label = _label(_money(0, profit), Ui.DISPLAY, GOOD if profit >= 0 else BAD)
	headline.add_theme_font_override("font", Ui.font(800))  # numbers must read at a glance
	_box.add_child(headline)
	_box.add_child(_label("▲ profit today" if profit >= 0 else "▼ loss today", Ui.TITLE, GOOD if profit >= 0 else BAD))
	# The profit counts up from ₦0, then punches.
	var juice: Dictionary = Data.game()["juice"] as Dictionary
	var count: Tween = headline.create_tween()
	count.tween_method(func(v: float) -> void: headline.text = _money(int(v), profit), 0.0, float(profit),
		float(juice["count_up_seconds"])).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	count.tween_callback(func() -> void:
		headline.text = _money(profit, profit)
		Juice.punch(headline, 1.3)
		AudioBus.play("coin" if profit >= 0 else "error"))
	_add_ledger(ledger)
	for m: String in METERS:
		var change: int = int(GameState.get(m)) - int(GameState.day_start.get(m, GameState.get(m)))
		var text: String = "%s  %s" % [METER_NAMES[m], _signed(change)]
		_box.add_child(_label(text, 48, GOOD if change > 0 else BAD if change < 0 else SAND))
	for warning: String in _warnings():
		_box.add_child(_label(warning, 44, BAD))
	_box.add_child(_drive_home(float(juice["drive_home_seconds"])))
	var next: Button = Button.new()
	next.text = "Next day"
	next.custom_minimum_size = Vector2(0, 190)
	next.pressed.connect(_on_next)
	_box.add_child(next)
	visible = true


# "+₦1,550" while counting: the sign follows the day's result, not the running number.
func _money(v: int, profit: int) -> String:
	return ("+" if profit >= 0 else "") + Ui.naira(v)


# The empty space above Next day: a road, and the bus driving home to park.
func _drive_home(seconds: float) -> Control:
	var road: Control = Control.new()
	road.size_flags_vertical = Control.SIZE_EXPAND_FILL
	road.custom_minimum_size.y = 150
	road.clip_contents = true
	var line: ColorRect = ColorRect.new()
	line.color = Color(SAND, 0.25)
	line.anchor_right = 1.0
	line.anchor_top = 1.0
	line.anchor_bottom = 1.0
	line.offset_top = -8
	road.add_child(line)
	var bus: BusArt = BusArt.new()
	bus.art_scale = 0.3
	road.add_child(bus)
	var drive: Tween = bus.create_tween()
	drive.tween_interval(0.05)  # once the road has its size
	drive.tween_callback(func() -> void:
		bus.position = Vector2(-bus.size.x, road.size.y - bus.size.y - 8))
	# The road has its size only once laid out, so the end point is read while driving.
	drive.tween_method(func(t: float) -> void:
		bus.position.x = lerpf(-bus.size.x, road.size.x * 0.6, t), 0.0, 1.0, seconds) 		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	return road


# "Earned · Spent" line; tapping it shows one line per source (fares, fuel, ...).
func _add_ledger(ledger: Dictionary) -> void:
	var toggle: Button = Button.new()
	toggle.flat = true
	toggle.text = "Earned %s · Spent %s · Details" % [Ui.naira(int(ledger["earned"])), Ui.naira(int(ledger["spent"]))]
	toggle.custom_minimum_size = Vector2(0, 126)
	toggle.add_theme_font_size_override("font_size", 44)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		toggle.add_theme_color_override(state, SAND)
	_box.add_child(toggle)
	var details: VBoxContainer = VBoxContainer.new()
	details.visible = false
	_box.add_child(details)
	for line: Dictionary in ledger["lines"]:
		var v: int = int(line["amount"])
		details.add_child(_label("%s  %s%s" % [LEDGER_NAMES.get(line["id"], line["id"]),
			"▲ +" if v > 0 else "▼ −", Ui.naira(absi(v))], 40, GOOD if v > 0 else BAD))
	toggle.pressed.connect(func() -> void: details.visible = not details.visible)


func _warnings() -> Array[String]:
	var out: Array[String] = []
	if not GameState.delivery_paid:
		out.append("Could not pay the owner! Strike %d of %d." % [GameState.owner_strikes, int(Data.game()["owner_strikes"])])
	if GameState.cash < 0:
		out.append("In debt: %s. Limit %s." % [Ui.naira(GameState.cash), Ui.naira(int(Data.game()["debt_limit"]))])
	for m: String in METERS:
		if int(GameState.get(m)) <= int(Data.game()["danger_at"]):
			out.append("%s is low!" % METER_NAMES[m])
	return out


func _on_next() -> void:
	visible = false
	loop.next_day()
	next_pressed.emit()


func _signed(v: int) -> String:
	if v > 0:
		return "▲ +%d" % v
	if v < 0:
		return "▼ −%d" % -v
	return "no change"


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
