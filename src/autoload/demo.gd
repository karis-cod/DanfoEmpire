# Demo video autopilot: plays the run in docs/DEMO_SCRIPT.md by itself, so the demo video
# can be recorded with the phone's screen recorder and no retakes. It taps the real buttons
# (real clicks, so sounds and press styles play) and shows a finger dot on each tap.
# On only in the demo APK (custom feature "demo": bash scripts/build_apk.sh demo) or on the
# desktop with `-- --demo`; everywhere else it does nothing. It keeps its own save.
# Everything it does (seed, pace, passengers, cards, choices) is in data/demo.json.
extends CanvasLayer

const SAVE: String = "user://demo_save.json"

var on: bool = false
var _cfg: Dictionary = {}
var _served: int = 0         # passengers served this run, for "overpay"
var _handled: String = ""    # the passenger (id + decided) already dealt with
var _shop_day: int = 0       # the day the shop was visited
var _runs: int = 0


func _ready() -> void:
	on = OS.has_feature("demo") or "--demo" in OS.get_cmdline_user_args()
	if not on:
		return
	layer = 200  # above every screen and the contrast filter
	_cfg = Data.load_file("demo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))  # fresh tips, no reputation
	SaveStore.path = SAVE
	Rng.fixed_seed = int(_cfg["seed"])
	EventBus.run_started.connect(_on_run_started)
	EventBus.day_started.connect(_on_day_started)
	_run.call_deferred()


func _on_run_started(_seed: int, _daily: bool) -> void:
	_runs += 1
	_served = 0
	if _runs == 1:
		GameState.script_types.assign(_cfg["passengers"] as Array)


func _on_day_started(_day: int, _route: String) -> void:
	var plan: Dictionary = _plan()
	GameState.script_cards.assign(plan.get("cards", []) as Array)
	if plan.has("card_after"):
		GameState.card_after.assign((plan["card_after"] as Array).map(func(v: Variant) -> int: return int(v)))


func _plan() -> Dictionary:
	if GameState.is_daily:
		return _cfg["daily"] as Dictionary
	var days: Array = _cfg["days"] as Array
	return days[mini(GameState.day, days.size()) - 1] as Dictionary


# The whole video, shot by shot (docs/DEMO_SCRIPT.md).
func _run() -> void:
	await _wait("menu")
	await _tap(_find(get_tree().current_scene, "Play"))
	await _until(func() -> bool: return _route() != null and (_route().get("_crew") as Control).visible)
	await _clear_tips()
	await _wait("crew")
	await _tap(_find(_route().get("_crew"), "Start the week"))
	await _play_until_end()  # Day 1 in full, then Day 2 until the bus dies
	await _wait("run_end")
	await _tap(_find(_route().get("_run_end"), "Play again"))
	await _until(func() -> bool: return (_route().get("_crew") as Control).visible)
	await _clear_tips()
	await _wait("crew")
	await _tap(_crew_tile(int(_cfg["locked_tile"])))  # a locked bus and its reputation price
	await _wait("sheet")
	await _tap(_find(_route().get("_crew"), "Close"))
	await _wait("short")
	get_tree().change_scene_to_file(PauseScreen.MAIN_MENU)
	await _until(func() -> bool: return _find(get_tree().current_scene, "Daily") != null)
	await _wait("menu_short")
	await _tap(_find(get_tree().current_scene, "Daily"))
	await _play_until_end()
	await _wait("run_end")
	await _tap(_find(_route().get("_run_end"), "Share result"))
	await _wait("run_end")
	await _tap(_find(_route().get("_run_end"), "Main menu"))
	await _wait("menu_short")
	_end_card()


# Plays whatever is on screen until the run end screen shows.
func _play_until_end() -> void:
	await _until(func() -> bool: return _route() != null)
	var r: Node = _route()
	while true:
		await _frame()
		if (r.get("_tips") as Control).visible:
			await _clear_tips()
		elif (r.get("_run_end") as Control).visible:
			return
		elif GameState.ended_reason != "":
			continue  # the run end screen is on its way
		elif (r.get("_card") as Control).visible:
			await _card_step(r)
		elif (r.get("_fuel_stop") as Control).is_visible_in_tree():
			await _tap(_find(r.get("_fuel_stop"), "Pay and go"))
		elif (r.get("_morning") as Control).visible:
			await _morning_step(r)
		elif (r.get("_evening") as Control).visible:
			await _wait("evening")
			await _tap(_find(r.get("_evening"), "Next day"))
		elif (r.get("_call") as Control).visible:
			await _call_step(r)
		else:
			var p: Dictionary = (r.get("_pax") as Passengers).current
			if p.is_empty() or (r.get("_collect") as Button).disabled:
				continue
			var key: String = str(p["id"]) + str(p["decided"])
			if key != _handled:
				_handled = key
				await _serve(r, p)


func _morning_step(r: Node) -> void:
	var m: Control = r.get("_morning")
	var plan: Dictionary = _plan()
	await _wait("morning")
	if plan.has("shop") and _shop_day != GameState.day:
		_shop_day = GameState.day
		await _tap(_find(m, "Shop"))
		await _wait("shop")
		var shop: Control = r.get("_shop_screen")
		var tile: Node = (shop.get("_tiles") as Dictionary).get(str(plan["shop"]))
		if tile != null:
			await _tap(_find(tile, "₦"))
			await _wait("shop")
		await _tap(_find(shop, "Back"))
		return  # the Morning shows again; the next pass picks the route
	var sliders: Array[Node] = m.find_children("*", "HSlider", true, false)
	if not sliders.is_empty():  # buy fuel: drag from the tank to enough for today, plus a little
		var slider: HSlider = sliders[0] as HSlider
		if slider.editable:
			var target: float = minf(slider.value + float(_cfg["fuel_extra"]), slider.max_value)
			slider.value = GameState.fuel
			_dot(slider.get_global_rect().get_center())
			var t: Tween = create_tween()
			t.tween_property(slider, "value", target, _pace("fuel_drag"))
			await t.finished
	for id: Variant in _cfg["routes"] as Array:
		if str(id) in GameState.routes_today:
			await _tap(_route_card(m, str(id)))
			return
	await _tap(_route_card(m, GameState.routes_today[0]))


func _call_step(r: Node) -> void:
	var calls: Array = _plan().get("calls", ["normal"]) as Array
	var call: String = str(calls[mini(GameState.stop, calls.size() - 1)])
	await _wait("call")
	var name: String = str(((Data.game()["fare_calls"] as Dictionary)[call] as Dictionary)["name"])
	await _tap(_find(r.get("_call"), name + "  ₦"))


func _card_step(r: Node) -> void:
	var card: Control = r.get("_card")
	var events: Events = r.get("_events")
	if events.current.is_empty():  # the result: read it, then Continue
		await _wait("card_result")
		await _tap(_find(card, "Continue"))
		if bool(_plan().get("end_after_card", false)) and GameState.ended_reason == "":
			GameState.apply({"bus": -GameState.bus})  # the engine gives up: Bus 0 ends the run
		return
	await _wait("card_read")
	var choices: Array = events.current["choices"] as Array
	var pick: int = int((_cfg["choices"] as Dictionary).get(str(events.current["id"]), 0))
	if not events.can_afford(pick):
		pick = -1
		for i: int in events.visible_choices():
			if events.can_afford(i):
				pick = i
				break
	if pick >= 0:
		await _tap(_find(card, str((choices[pick] as Dictionary)["label"])))


# One passenger: exact payers Collect, fake notes are rejected, students get the discount,
# everyone else gets exact change (or, for "overpay", one note too many).
func _serve(r: Node, p: Dictionary) -> void:
	await _wait("first_look")
	if bool(p.get("exact", false)):
		_served += 1
		await _tap(r.get("_collect"))
		return
	if bool(p["fake"]):
		_served += 1
		await _tap(r.get("_reject"))
		return
	if int(p["discount"]) > 0 and not bool(p["decided"]):
		await _tap(r.get("_grant"))  # the passenger comes back with the new fare
		return
	var overpay: bool = float(_served) in (_cfg["overpay"] as Array)
	_served += 1
	var change: Change = r.get("_change")
	var pax: Passengers = r.get("_pax")
	var buttons: Array[Button] = r.get("_note_buttons")
	var notes: Array[int] = r.get("_notes")
	var id: String = str(p["id"])
	# Stop as soon as this passenger is done: never tap notes for the next one.
	while not change.done and str(pax.current.get("id", "")) == id:
		var left: int = change.due - change.total()
		await _tap(buttons[_note_for(notes, left, overpay)])
		await _wait("between_notes")


# Largest note that fits; for "overpay", the smallest note bigger than what is left.
func _note_for(notes: Array[int], left: int, overpay: bool) -> int:
	if overpay:
		for i: int in notes.size():
			if notes[i] > left:
				return i
	for i: int in range(notes.size() - 1, -1, -1):
		if notes[i] <= left:
			return i
	return 0


func _crew_tile(index: int) -> Button:
	var tiles: Array[Node] = (_route().get("_crew") as Node).find_children("*", "Button", true, false)
	var shown: Array[Button] = []
	for t: Node in tiles:
		if (t as Button).text == "" and (t as Button).is_visible_in_tree():
			shown.append(t as Button)
	return shown[index] if index < shown.size() else null


func _clear_tips() -> void:
	var r: Node = _route()
	if r == null:
		return
	var tips: Control = r.get("_tips")
	while tips.visible:
		await _wait("tip")
		await _tap(_find(tips, "Got it"), false)


# A real click in the middle of the button, with a finger dot. If the click did not land
# (something on top), the button is pressed directly so the video never stalls.
func _tap(b: Button, clear_tips: bool = true) -> void:
	if clear_tips:
		await _clear_tips()
	await _wait("before_tap")
	if b == null or not is_instance_valid(b) or not b.is_visible_in_tree():
		return
	var centre: Vector2 = b.get_global_rect().get_center()
	_dot(centre)
	var fired: Array[bool] = [false]
	var mark: Callable = func() -> void: fired[0] = true
	b.pressed.connect(mark, CONNECT_ONE_SHOT)
	var at: Vector2 = get_tree().root.get_final_transform() * centre
	var move: InputEventMouseMotion = InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	Input.parse_input_event(move)
	_click(at, true)
	await _frame()
	_click(at, false)
	await _frame()
	await _frame()
	if is_instance_valid(b):
		if b.pressed.is_connected(mark):
			b.pressed.disconnect(mark)
		if not fired[0] and not b.disabled and b.is_visible_in_tree():
			b.button_down.emit()
			b.pressed.emit()


func _click(at: Vector2, down: bool) -> void:
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	Input.parse_input_event(e)


# The finger dot: a white ring that grows and fades where the tap lands.
func _dot(centre: Vector2) -> void:
	var d: Panel = Panel.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.45)
	sb.set_corner_radius_all(60)
	sb.set_border_width_all(6)
	sb.border_color = Color("#16130F")
	d.add_theme_stylebox_override("panel", sb)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.size = Vector2(120, 120)
	d.pivot_offset = d.size / 2
	d.position = centre - d.size / 2
	add_child(d)
	d.scale = Vector2(0.6, 0.6)
	var t: Tween = d.create_tween().set_parallel()
	t.tween_property(d, "scale", Vector2(1.2, 1.2), 0.5)
	t.tween_property(d, "modulate:a", 0.0, 0.5).set_delay(0.2)
	t.chain().tween_callback(d.queue_free)


# Last shot: the name and where to get it, over the main menu.
func _end_card() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.color = Color("#16130F")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 40)
	bg.add_child(box)
	var lines: Array = _cfg["end_card"] as Array
	for i: int in lines.size():
		var l: Label = Label.new()
		l.text = str(lines[i])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", Color("#F7C600") if i == 0 else Color("#FFFAF0"))
		l.add_theme_font_size_override("font_size", Ui.DISPLAY if i == 0 else Ui.TITLE if i == 1 else 44)
		l.add_theme_font_override("font", Ui.display_font() if i == 0 else Ui.font(800))
		box.add_child(l)
	bg.modulate.a = 0.0
	create_tween().tween_property(bg, "modulate:a", 1.0, float(_pace("end_fade")))


func _route() -> Node:
	var s: Node = get_tree().current_scene
	return s if s != null and "_pax" in s and s.is_node_ready() else null


# Last visible button whose text holds `text` (the last one is on top).
func _route_card(m: Node, id: String) -> Button:
	for n: Node in m.find_children("*", "Button", true, false):
		if n.get_meta("route", "") == id and not n.is_queued_for_deletion():
			return n as Button
	return null


func _find(root: Node, text: String) -> Button:
	if root == null:
		return null
	var found: Button = null
	for n: Node in root.find_children("*", "Button", true, false):
		var b: Button = n as Button
		if text in b.text and b.is_visible_in_tree():
			found = b
	return found


func _until(done: Callable) -> void:
	while not bool(done.call()):
		await _frame()


func _pace(key: String) -> float:
	return float((_cfg["pace"] as Dictionary)[key])


func _wait(key: String) -> void:
	await get_tree().create_timer(_pace(key)).timeout


func _frame() -> void:
	await get_tree().process_frame
