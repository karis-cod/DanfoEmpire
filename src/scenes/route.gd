# Route screen: one passenger at a time, tap notes to give change, 4 to 6 stops a day.
# Calls one system function per tap; reads state from EventBus signals.
# Hosts the top bar (src/ui/hud.gd), Morning and Evening (src/ui/) so the systems live
# for the whole run, plus the Pause menu (src/ui/pause.gd) and the Run end screen (src/ui/run_end.gd).
extends Control

const INK: Color = Color("#16130F")
const DARK: Color = Color("#221D17")
const PAPER: Color = Color("#FFFAF0")
const SAND: Color = Color("#E6D3B3")
const MUTED: Color = Ui.MUTED
const YELLOW: Color = Color("#F7C600")
const GOOD: Color = Ui.GOOD_LIGHT  # gains on the dark sheet
const BAD: Color = Ui.BAD_LIGHT    # losses on the dark sheet
const NOTE_COLOURS: Array[Color] = Ui.NOTE_COLOURS
const STREET: Texture2D = preload("res://assets/art/street.svg")
const PASSENGER_ART: String = "res://assets/art/passenger_%s.svg"
var _loop: DayLoop = DayLoop.new()
var _meters: Meters = Meters.new()
var _pax: Passengers = Passengers.new()
var _change: Change = Change.new()
var _events: Events = Events.new()
var _shop: Shop = Shop.new()
var _notes: Array[int] = []
var _last_cash_delta: int = 0

var _stop: Label
var _bubble: Label
var _figure: TextureRect
var _type: Label
var _waiting: Label
var _patience: ProgressBar
var _paid: Label
var _due: Label
var _given: HBoxContainer
var _msg: Label
var _choice_row: HBoxContainer
var _ask: Label
var _grant: Button
var _refuse: Button
var _reject: Button
var _note_buttons: Array[Button] = []
var _morning: Morning
var _evening: Evening
var _card: EventCard
var _shop_screen: ShopScreen
var _crew: CrewScreen
var _run_end: RunEndScreen
var _pause: PauseScreen
var _travel: Control
var _travel_text: Label
var _travel_levels: Label
var _fuel_stop: Control      # "OUT OF FUEL!": the bus stops, a big card, Pay and go
var _fuel_cost: Label
var _roadside_pending: int = 0  # set by fuel_ran_out, just before the drive starts
var _roadside: int = 0       # this drive's roadside fuel; the trip waits until Pay and go
var _travel_bus: BusArt
var _travel_tween: Tween
var _call: Control           # at a stop: crowd, seats and the Cheap / Normal / High fare call
var _call_box: VBoxContainer
var _squeeze: bool = false
var _collect: Button
var _tips: Tips
var _fx: Control            # above the screens: big meter pops and the danger edge
var _danger_edge: Panel     # red pulsing screen edge while any meter is in danger
var _danger_pulse: Tween
var _layout: VBoxContainer
var _body: Control           # everything below the top bar: route, travel, call, Morning, ...


# Leaving the run (to the main menu): no card song or street noise left playing.
func _exit_tree() -> void:
	AudioBus.leave_run()


func _ready() -> void:
	for n: Variant in Data.game()["notes"]:
		_notes.append(int(n))
	_build_ui()
	EventBus.cash_changed.connect(_on_cash_changed)
	EventBus.stop_started.connect(_on_stop_started)
	EventBus.passenger_arrived.connect(_on_passenger_arrived)
	EventBus.change_updated.connect(_on_change_updated)
	EventBus.passenger_served.connect(_on_served)
	EventBus.passenger_left.connect(_on_left)
	EventBus.run_ended.connect(_on_run_ended)
	EventBus.meter_changed.connect(_on_meter_changed)
	EventBus.stop_arrived.connect(_on_stop_arrived)
	# It fires just before the drive; the travel screen then plays the out-of-fuel stop.
	EventBus.fuel_ran_out.connect(func(cost: int) -> void: _roadside_pending = cost)
	if SaveStore.take_loaded():
		_resume()
	else:
		_new_run()


func _process(delta: float) -> void:
	if _card.visible or _tips.visible or _roadside > 0:
		return  # the trip waits for the card, a tip, or Pay and go after running dry
	_pax.tick(delta)
	if not _pax.current.is_empty():
		_patience.value = _pax.patience_left / float(_pax.current["patience"]) * _patience.max_value


# A new run starts on the "Your crew" screen; its Start button starts the week.
func _new_run() -> void:
	_run_end.visible = false
	if SaveStore.take_daily():
		_start_daily()
		return
	# Desktop screenshots skip the crew and Morning taps: godot ... route.tscn -- --route=yaba
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--route="):
			_loop.start_run(false)
			_loop.choose_route(arg.trim_prefix("--route="))
			return
	_crew.open()
	_tips.show_tip("crew")


# Daily route: today's seed for everyone, with the Classic Danfo and Sola so it is fair.
func _start_daily() -> void:
	_run_end.visible = false
	_crew.visible = false
	_loop.start_run(true)
	_morning.show_day()


func _on_crew_chosen(bus_type: String, driver: String) -> void:
	_loop.start_run(false, bus_type, driver)
	_morning.show_day()


# Continue from the main menu. DayLoop restarts the saved stop or the evening itself;
# the Morning and a saved event card need this scene.
func _resume() -> void:
	match _loop.resume():
		"morning":
			_morning.show_day()
		"card":
			_events.resume()


func _on_cash_changed(old_value: int, new_value: int) -> void:
	_last_cash_delta = new_value - old_value


func _on_stop_started(stop_index: int, stop_count: int) -> void:
	var stops: Array = Data.find("routes", "routes", GameState.route_id)["stops"] as Array
	_stop.text = "Stop %d of %d · %s" % [stop_index + 1, stop_count, stops[stop_index]]
	_show_travel("On the way to %s…" % stops[stop_index])


# Seats beside the passenger (fuel has its own gauge in the top bar).
func _status() -> String:
	return "Seats free %d/%d" % [GameState.seats_free(), GameState.seats()]


# At the stop: the crowd waits for the fare call. One tap; the last call is highlighted.
func _on_stop_arrived(crowd: int, seats_free: int) -> void:
	_travel.visible = false
	if _travel_tween != null:
		_travel_tween.kill()
	_squeeze = false
	_fill_call(crowd, seats_free)
	_call.visible = true
	_tips.show_tip("fare_call")
	if int(_pax.preview("cheap")["extra"]) > 0:
		_tips.show_tip("squeeze")


func _fill_call(crowd: int, seats_free: int) -> void:
	for c: Node in _call_box.get_children():
		c.queue_free()
	_call_box.add_child(_centred(_stop.text, Ui.LABEL, MUTED))
	var title: Label = _centred("Call your fare", Ui.HEADLINE, INK)
	title.add_theme_font_override("font", Ui.font(800))  # plain shapes: read at a glance
	_call_box.add_child(title)
	var facts: HBoxContainer = HBoxContainer.new()
	facts.alignment = BoxContainer.ALIGNMENT_CENTER
	facts.add_theme_constant_override("separation", 16)
	_call_box.add_child(facts)
	for fact: String in ["%d waiting" % crowd, "%d seats free" % seats_free]:
		var chip: PanelContainer = PanelContainer.new()
		chip.add_theme_stylebox_override("panel", Ui.box(PAPER, 12, 0, Ui.OUTLINE, 14))
		chip.add_child(_label(fact, Ui.LABEL, INK))
		facts.add_child(chip)
	var hint: String = "High fare: more per rider, fewer board. Cheap: full bus, Goodwill up."
	_call_box.add_child(_centred(hint if GameState.day <= 2 else "", 36, MUTED))
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_call_box.add_child(spacer)
	var extra: int = int(_pax.preview("cheap")["extra"])
	if extra > 0:  # more people than seats at some price: offer to pack them in
		var sq: Button = Button.new()
		sq.text = "Squeeze extra riders: %s\nMore cash · Bus wears · officers likelier" % ("ON ✓" if _squeeze else "OFF")
		_style_button(sq, Ui.BAD if _squeeze else Color("#FFFAF0"), Ui.CAPTION, Ui.TAP + 20, PAPER if _squeeze else INK)
		if not _squeeze:
			Ui.style_button(sq, PAPER, INK, Ui.OUTLINE)
		sq.pressed.connect(func() -> void:
			_squeeze = not _squeeze
			_fill_call(crowd, seats_free))
		_call_box.add_child(sq)
	var calls: Dictionary = Data.game()["fare_calls"] as Dictionary
	for id: String in calls:
		var p: Dictionary = _pax.preview(id)
		var board: int = int(p["board"]) + (int(p["extra"]) if _squeeze else 0)
		var b: Button = Button.new()
		b.text = "%s  ₦%d\n%d board" % [(calls[id] as Dictionary)["name"], int(p["fare"]), board]
		b.custom_minimum_size.y = 190
		# The last call is the default: yellow and outlined (and a ✓, never colour alone).
		if id == GameState.fare_call:
			b.text = "✓ " + b.text
			Ui.style_button(b, YELLOW, INK, Ui.OUTLINE)
		else:
			b.theme_type_variation = "Choice"
		b.pressed.connect(func() -> void:
			_call.visible = false
			_pax.call_fare(id, _squeeze))
		_call_box.add_child(b)


func _centred(text: String, size: int, color: Color) -> Label:
	var l: Label = _label(text, size, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


# Loading state between stops: the bus drives across while Passengers counts the trip.
func _show_travel(text: String) -> void:
	_travel_text.text = text
	# What the meters are doing to this trip, so the player sees why it is slow or busy.
	var lines: Array[String] = []
	for l: Dictionary in GameState.meter_levels():
		lines.append(_level_line(l))
	_travel_levels.text = "\n".join(lines)
	_roadside = _roadside_pending  # only this drive's, never a stale one
	_roadside_pending = 0
	_travel.visible = true
	if _travel_tween != null:
		_travel_tween.kill()
	var width: float = _travel_bus.get_combined_minimum_size().x
	if _roadside > 0:
		# Out of fuel: the bus rolls in, sputters to a stop mid-screen, then the big card.
		_travel_tween = _travel_bus.create_tween()
		_travel_tween.tween_property(_travel_bus, "position:x", (size.x - width) / 2, Passengers.travel_time()) \
			.from(-width).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		_travel_tween.tween_callback(_run_dry)
		return
	_drive(-width)


# Loops until a passenger arrives: the trip can last longer than one pass when an
# event card pauses it, and the bus must never be gone while the text still shows.
func _drive(from_x: float) -> void:
	_travel_tween = _travel_bus.create_tween().set_loops()
	_travel_tween.tween_property(_travel_bus, "position:x", size.x, Passengers.travel_time()).from(from_x)


# The tank is dry: shake, red flash, alarm, buzz, then "OUT OF FUEL!" with Pay and go.
func _run_dry() -> void:
	Juice.shake(_travel_bus)
	Juice.flash(_travel, Ui.BAD_LIGHT)
	AudioBus.play("danger")
	Input.vibrate_handheld(int((Data.game()["juice"] as Dictionary)["alarm_vibrate_ms"]))
	_fuel_cost.text = "▼ −" + Ui.naira(_roadside)
	var wait: Tween = create_tween()
	wait.tween_interval(0.5)
	wait.tween_callback(func() -> void:
		_fuel_stop.visible = true
		Juice.punch(_fuel_stop.get_child(0) as Control, 1.08))


func _pay_and_go() -> void:
	_fuel_stop.visible = false
	_roadside = 0
	if _travel_tween != null:
		_travel_tween.kill()
	_drive(_travel_bus.position.x)


# A meter crossed into a level: say so at once, in the Route sheet.
func _on_meter_changed(meter: String, old_value: int, new_value: int) -> void:
	_meter_fx(meter, new_value - old_value)
	var before: Array[Dictionary] = GameState.levels_at(meter, old_value)
	for l: Dictionary in GameState.levels_at(meter, new_value):
		if not l in before and GameState.ended_reason == "":
			var good: bool = bool(l["good"])
			_say(_level_line(l), GOOD if good else BAD)
			AudioBus.play("choose" if good else "danger")


# Meters you notice: a big change pops in the middle of the screen, the first drop of each
# meter explains what 0 means (one tip each), and the screen edge pulses red in danger.
func _meter_fx(meter: String, d: int) -> void:
	_update_danger_edge()
	if d == 0 or GameState.ended_reason != "":
		return
	if absi(d) >= int((Data.game()["juice"] as Dictionary)["big_change"]):
		var text: String = "%s %s%d" % [GameState.METER_NAMES[meter], "▲ +" if d > 0 else "▼ −", absi(d)]
		Juice.pop(_fx, text, GOOD if d > 0 else BAD, Vector2(size.x * 0.22, size.y * 0.42), 88)
	if d < 0:
		_tips.show_tip("drop_" + meter)


func _update_danger_edge() -> void:
	var danger: int = int(Data.game()["danger_at"])
	var on: bool = GameState.ended_reason == ""
	if on:
		on = false
		for m: String in GameState.METERS:
			on = on or int(GameState.get(m)) <= danger
	if on and not _danger_edge.visible:
		_danger_edge.visible = true
		_danger_pulse = Juice.pulse(_danger_edge)
	elif not on and _danger_edge.visible:
		_danger_edge.visible = false
		if _danger_pulse != null:
			_danger_pulse.kill()


# "Bus 25 · Worn out: slower trips, more breakdowns"
func _level_line(l: Dictionary) -> String:
	var m: String = str(l["meter"])
	return "%s %d · %s: %s" % [GameState.METER_NAMES[m], int(GameState.get(m)), l["name"], l["text"]]

func _on_passenger_arrived(p: Dictionary) -> void:
	_travel.visible = false
	if _travel_tween != null:
		_travel_tween.kill()
	var fake: bool = bool(p["fake"])
	_bubble.text = str(p["line"])
	_figure.texture = _passenger_art(str(p["type"]))
	_type.text = str(p["name"])
	_waiting.text = str(p["name"]) + "\n" + ("+%d waiting\n" % _pax.waiting() if _pax.waiting() > 0 else "") + _status()
	_paid.text = "Paid ₦%d · Fare ₦%d" % [int(p["paid"]), int(p["fare"])]
	# Exact payers: one tap on Collect, no notes.
	var exact: bool = bool(p.get("exact", false))
	_collect.visible = exact
	_collect.text = "Collect ₦%d" % int(p["fare"])
	# Their request sits right under the price, with its buttons on the same row.
	var asks: bool = int(p["discount"]) > 0 and not bool(p["decided"])
	_grant.visible = asks
	_refuse.visible = asks
	_reject.visible = fake  # the tell: a faded note, and only then a Reject button
	_choice_row.visible = asks or fake or exact
	if not bool(p["decided"]):
		_tips.show_tip("exact" if exact else "fake" if fake else "student" if asks else "change")
	_ask.text = "Wants ₦%d off" % int(p["discount"]) if asks else "Faded note!" if fake else "Exact fare!"
	_grant.text = "Grant"
	_msg.text = ("Tap Collect" if exact else "Tap notes to give change") if GameState.day == 1 else ""
	_msg.add_theme_color_override("font_color", SAND)
	_set_taps_enabled(true)
	for b: Button in _note_buttons:
		b.disabled = exact
	if not bool(p["decided"]):  # a new passenger, not the re-announce after a discount
		_figure.pivot_offset = Vector2(_figure.size.x / 2, _figure.size.y)
		_figure.scale = Vector2(0.4, 0.4)
		_figure.modulate.a = 1.0
		(_figure.get_parent() as Container).queue_sort()  # back to its place after walking off
		_figure.create_tween().tween_property(_figure, "scale", Vector2.ONE, 0.3) 			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Juice.punch(_bubble.get_parent() as Control, 1.1)


# Own SVG art per passenger type (assets/art); regular if a type has none.
func _passenger_art(type: String) -> Texture2D:
	var path: String = PASSENGER_ART % type
	return load(path if ResourceLoader.exists(path) else PASSENGER_ART % "regular") as Texture2D


func _on_change_updated(given: Array[int], due: int) -> void:
	var left: int = due - _change.total()
	_due.text = "Give ₦%d" % maxi(left, 0) if due > 0 else "No change"
	for c: Node in _given.get_children():
		c.queue_free()
	for v: int in given:
		var b: Button = Button.new()
		b.text = "₦%d" % v
		b.set_meta("sound", "swish")
		_style_button(b, DARK.lightened(0.2), 40, 100)
		b.pressed.connect(_change.remove_note.bind(v))
		_given.add_child(b)


func _on_served(result: String) -> void:
	_set_taps_enabled(false)
	_leave(result == "exact")
	match result:
		"exact":
			_say("Exact change! ▲ +₦%d" % _last_cash_delta, GOOD)
		"overpaid":
			_say("Too much change! ▼ −₦%d" % _change.lost, BAD)
		"accepted_fake":
			_say("Fake note! ▼ −₦%d" % _change.lost, BAD)
		"rejected_fake":
			_say("Fake note rejected. They leave.", SAND)


func _on_left(_id: String) -> void:
	_set_taps_enabled(false)
	_say("They walked off! ▼ Goodwill", BAD)
	_leave(false)


# Served: hop into the bus (up). Walked off or turned away: slide off to the side.
func _leave(boarded: bool) -> void:
	var t: Tween = _figure.create_tween().set_parallel()
	if boarded:
		t.tween_property(_figure, "scale", Vector2(0.2, 0.2), 0.35).set_ease(Tween.EASE_IN)
	else:
		t.tween_property(_figure, "position:x", _figure.position.x + 400.0, 0.4).set_ease(Tween.EASE_IN)
	t.tween_property(_figure, "modulate:a", 0.0, 0.4)


# Run end: a short beat so the player sees what hit them, then the score card.
func _on_run_ended(reason: String) -> void:
	_set_taps_enabled(false)
	var wait: Tween = create_tween()
	wait.tween_interval(0.8)
	wait.tween_callback(func() -> void:
		for screen: Control in [_morning, _evening, _card, _shop_screen, _travel]:
			screen.visible = false
		_run_end.show_result(reason))


# Android Back / Esc with the pause menu closed: leave from the crew or run end screens
# (no run in play), otherwise pause.
func _on_back() -> void:
	if _crew.visible or _run_end.visible:
		get_tree().change_scene_to_file(PauseScreen.MAIN_MENU)
	elif GameState.ended_reason == "":
		_pause.open()


func _say(text: String, color: Color) -> void:
	_msg.text = text
	_msg.add_theme_color_override("font_color", color)
	Juice.punch(_msg, 1.15)


func _set_taps_enabled(on: bool) -> void:
	for b: Button in _note_buttons:
		b.disabled = not on
	for b: Button in [_grant, _refuse, _reject, _collect]:
		b.disabled = not on
	for c: Node in _given.get_children():
		(c as Button).disabled = not on
	if not on:
		_patience.value = 0


func _build_ui() -> void:
	# Also resets offsets, so a root node nudged in the editor cannot shift the screen.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sky: ColorRect = ColorRect.new()
	sky.color = SAND
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sky)
	# Top bar, then the body, in one column: the body starts where the bar really ends.
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.add_theme_constant_override("separation", 0)
	add_child(column)
	var hud: Hud = Hud.new()
	column.add_child(hud)
	hud.pause_pressed.connect(func() -> void: _pause.open())
	_body = Control.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_body)
	_layout = VBoxContainer.new()
	Ui.below_hud(_layout)
	_layout.add_theme_constant_override("separation", 0)
	_body.add_child(_layout)
	_build_passenger_area()
	_build_sheet()
	_build_travel()
	_build_call()
	_morning = Morning.new()
	_morning.loop = _loop
	_body.add_child(_morning)
	_evening = Evening.new()
	_evening.loop = _loop
	_evening.next_pressed.connect(func() -> void:
		hud.refresh()  # next_day() has no signal; show the new day number
		_morning.show_day())
	_body.add_child(_evening)
	_shop_screen = ShopScreen.new()
	_shop_screen.shop = _shop
	_shop_screen.back_pressed.connect(func() -> void: _morning.show_day())
	_morning.shop_pressed.connect(_shop_screen.open)
	_body.add_child(_shop_screen)
	_card = EventCard.new()
	_card.events = _events
	_body.add_child(_card)
	_crew = CrewScreen.new()
	_crew.start_pressed.connect(_on_crew_chosen)
	add_child(_crew)
	_run_end = RunEndScreen.new()
	_run_end.play_again.connect(func() -> void:
		if GameState.is_daily:
			_start_daily()  # replays allowed; the best counts
		else:
			_new_run())
	_run_end.main_menu.connect(func() -> void: get_tree().change_scene_to_file(PauseScreen.MAIN_MENU))
	add_child(_run_end)
	_fx = Control.new()
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx)
	_danger_edge = Panel.new()
	var edge: StyleBoxFlat = StyleBoxFlat.new()
	edge.draw_center = false
	edge.set_border_width_all(18)
	edge.border_color = Ui.BAD_LIGHT
	_danger_edge.add_theme_stylebox_override("panel", edge)
	_danger_edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_danger_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_danger_edge.visible = false
	_fx.add_child(_danger_edge)
	EventBus.run_started.connect(func(_s: int, _d: bool) -> void: _update_danger_edge())
	EventBus.run_ended.connect(func(_r: String) -> void: _update_danger_edge())
	EventBus.day_started.connect(func(_d: int, _r: String) -> void: _update_danger_edge())  # also after Continue
	_tips = Tips.new()
	# Desktop screenshots (--route=) skip the tips.
	_tips.enabled = not " ".join(OS.get_cmdline_user_args()).contains("--route=")
	add_child(_tips)
	_pause = PauseScreen.new()  # last: above everything, tips included
	_pause.back_requested.connect(_on_back)
	add_child(_pause)
	_morning.visibility_changed.connect(func() -> void:
		if _morning.visible:
			_tips.show_tip("morning")
			if GameState.day >= int(Data.game()["shop_from_day"]):
				_tips.show_tip("shop"))
	EventBus.event_card_shown.connect(func(_id: String) -> void:
		_tips.show_tip("card")
		for i: int in _events.visible_choices():
			if str(((_events.current["choices"] as Array)[i] as Dictionary).get("needs_upgrade", "")) != "":
				_tips.show_tip("upgrade_option"))
	EventBus.day_ended.connect(func(_ledger: Dictionary) -> void:
		if GameState.ended_reason == "":
			_tips.show_tip("evening")
			if not GameState.delivery_paid:
				_tips.show_tip("strike"))
	EventBus.meter_in_danger.connect(func(_m: String) -> void: _tips.show_tip("danger"))


func _build_passenger_area() -> void:
	# The bus stop (own art) fills whatever height is left: more street on tall phones.
	var stage: Control = Control.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.clip_contents = true
	_layout.add_child(stage)
	var street: TextureRect = TextureRect.new()
	street.texture = STREET
	street.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	street.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	street.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.add_child(street)
	var area: VBoxContainer = VBoxContainer.new()
	area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	area.alignment = BoxContainer.ALIGNMENT_CENTER
	area.add_theme_constant_override("separation", 16)
	stage.add_child(area)
	_stop = _label("", Ui.LABEL, INK)
	_stop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sign: PanelContainer = PanelContainer.new()  # the stop name on a yellow sign
	sign.add_theme_stylebox_override("panel", Ui.box(YELLOW, 12, 0, Ui.OUTLINE, 12))
	sign.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sign.add_child(_stop)
	area.add_child(sign)
	var bubble: PanelContainer = PanelContainer.new()
	bubble.theme_type_variation = "Bubble"
	bubble.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	area.add_child(bubble)
	_bubble = _label("", 56, INK)
	_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bubble.custom_minimum_size = Vector2(820, 0)
	bubble.add_child(_bubble)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 32)
	area.add_child(row)
	var person: VBoxContainer = VBoxContainer.new()
	row.add_child(person)
	_figure = TextureRect.new()
	_figure.custom_minimum_size = Vector2(180, 264)
	_figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	person.add_child(_figure)
	_type = _label("", 32, INK)
	_type.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	person.add_child(_type)
	_type.visible = false  # the type is the first line of the info chip (readable on the street)
	var info: PanelContainer = PanelContainer.new()  # readable over the busy street
	info.add_theme_stylebox_override("panel", Ui.box(PAPER, 16, 0, Ui.OUTLINE, 14))
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(info)
	_waiting = _label("", Ui.CAPTION, INK)
	info.add_child(_waiting)


func _build_sheet() -> void:
	var sheet: PanelContainer = PanelContainer.new()
	sheet.theme_type_variation = "Sheet"
	_layout.add_child(sheet)
	var margin: MarginContainer = MarginContainer.new()
	for side: String in ["left", "right", "top"]:
		margin.add_theme_constant_override("margin_" + side, 0)  # the Sheet style pads 40
	# Keep the note buttons clear of the phone's navigation bar / gesture area.
	margin.add_theme_constant_override("margin_bottom", int(Data.game()["notes_bottom_gap"]) + _safe_bottom())
	sheet.add_child(margin)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	margin.add_child(box)

	_patience = ProgressBar.new()
	_patience.show_percentage = false
	_patience.custom_minimum_size = Vector2(0, 20)
	_patience.add_theme_stylebox_override("background", _box(DARK.lightened(0.15), 10, 0))
	_patience.add_theme_stylebox_override("fill", _box(SAND, 10, 0))
	box.add_child(_patience)
	_paid = _label("", 52, SAND)
	_paid.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_paid)

	_choice_row = HBoxContainer.new()
	_choice_row.visible = false
	_choice_row.add_theme_constant_override("separation", 20)
	box.add_child(_choice_row)
	_ask = _label("", 48, YELLOW)
	_ask.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ask.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_choice_row.add_child(_ask)
	_grant = _choice_button("Grant", Color("#1F7A45"), _pax.grant_discount)
	_refuse = _choice_button("Refuse", Color("#B3261E"), _pax.refuse_discount)
	_reject = _choice_button("Reject", Color("#B3261E"), _change.reject_note)
	_collect = _choice_button("Collect", Color("#1F7A45"), _change.collect)
	_collect.set_meta("sound", "cash")

	_due = _label("", 104, YELLOW)
	_due.add_theme_font_override("font", Ui.font(800))  # plain shapes: read at a glance
	_due.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_due)

	# Notes in a 2x2 grid right under "Give ₦X": big, close to the eye and the thumb.
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 24)
	box.add_child(grid)
	for i: int in _notes.size():
		var b: Button = Button.new()
		b.text = "₦%d" % _notes[i]
		b.set_meta("sound", "swish")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(b, NOTE_COLOURS[i % NOTE_COLOURS.size()], 72, 168)
		b.pressed.connect(_change.add_note.bind(_notes[i]))
		grid.add_child(b)
		_note_buttons.append(b)

	_given = HBoxContainer.new()
	_given.alignment = BoxContainer.ALIGNMENT_CENTER
	_given.custom_minimum_size = Vector2(0, 100)
	_given.add_theme_constant_override("separation", 16)
	box.add_child(_given)
	_msg = _label("", 40, SAND)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_msg)


# Height hidden under a notch-style bottom inset (gesture bar), in base (1080x1920) pixels.
func _safe_bottom() -> int:
	return Ui.safe(self).y


func _choice_button(text: String, color: Color, action: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size.x = 240
	_style_button(b, color, 48, 130)
	b.pressed.connect(action)
	_choice_row.add_child(b)
	return b


func _build_travel() -> void:
	_travel = ColorRect.new()
	(_travel as ColorRect).color = Color("#F6ECD9")
	Ui.below_hud(_travel)
	_travel.visible = false
	_body.add_child(_travel)
	_travel_bus = BusArt.new()
	_travel_bus.art_scale = 0.45
	_travel_bus.anchor_top = 0.35
	_travel_bus.anchor_bottom = 0.35
	_travel.add_child(_travel_bus)
	_travel_text = _label("", 60, INK)
	_travel_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # long stops, e.g. Tafawa Balewa Square
	_travel_text.anchor_left = 0.06
	_travel_text.anchor_right = 0.94
	_travel_text.anchor_top = 0.55
	_travel_text.anchor_bottom = 0.55
	_travel_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_travel.add_child(_travel_text)
	_travel_levels = _label("", 40, MUTED)
	_travel_levels.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_travel_levels.anchor_left = 0.06
	_travel_levels.anchor_right = 0.94
	_travel_levels.anchor_top = 0.68
	_travel_levels.anchor_bottom = 0.68
	_travel_levels.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_travel.add_child(_travel_levels)
	_build_fuel_stop()


# "OUT OF FUEL!" over the travel screen (the top bar stays visible: cash and fuel move).
func _build_fuel_stop() -> void:
	_fuel_stop = ColorRect.new()
	(_fuel_stop as ColorRect).color = Color(INK, 0.7)
	_fuel_stop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fuel_stop.visible = false
	_travel.add_child(_fuel_stop)
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", Ui.card(PAPER, 40))
	card.anchor_left = 0.06
	card.anchor_right = 0.94
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	_fuel_stop.add_child(card)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	card.add_child(box)
	var disc: PanelContainer = PanelContainer.new()  # same badge as the event cards
	disc.add_theme_stylebox_override("panel", Ui.box(Ui.BAD, 999, 0, Ui.OUTLINE + 2, 20))
	disc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var can: IconArt = IconArt.new("fuel", 160)
	can.tint = PAPER
	disc.add_child(can)
	box.add_child(disc)
	var title: Label = _centred("OUT OF FUEL!", Ui.HEADLINE, Ui.BAD)
	title.add_theme_font_override("font", Ui.font(800))
	box.add_child(title)
	box.add_child(_centred("A roadside seller fills your tank for the rest of the trip, at twice the pump price.", 44, INK))
	_fuel_cost = _centred("", Ui.DISPLAY - 24, Ui.BAD)
	_fuel_cost.add_theme_font_override("font", Ui.font(800))
	box.add_child(_fuel_cost)
	box.add_child(_centred("Fill up more in the morning.", 40, MUTED))
	var go: Button = Ui.button("Pay and go", "", 170)
	go.add_theme_font_size_override("font_size", Ui.TITLE)
	go.pressed.connect(_pay_and_go)
	box.add_child(go)


func _build_call() -> void:
	_call = ColorRect.new()
	(_call as ColorRect).color = Color("#F6ECD9")
	Ui.below_hud(_call)
	_call.visible = false
	_body.add_child(_call)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	margin.add_theme_constant_override("margin_bottom", 48 + _safe_bottom())
	_call.add_child(margin)
	_call_box = VBoxContainer.new()
	_call_box.add_theme_constant_override("separation", 24)
	margin.add_child(_call_box)


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _box(color: Color, radius: int, pad: int = 24) -> StyleBoxFlat:
	return Ui.box(color, radius, 0, 0, pad)


func _style_button(b: Button, color: Color, font_size: int, height: int, text: Color = PAPER) -> void:
	Ui.style_button(b, color, text)
	b.custom_minimum_size = Vector2(b.custom_minimum_size.x, height)
	b.add_theme_font_size_override("font_size", font_size)
