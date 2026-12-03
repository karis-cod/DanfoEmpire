# Main menu: logo, a placeholder danfo, and Play in the thumb zone.
# With a saved run, Continue is the main button and Play becomes "New run".
# Later states (daily played, unlock badge) come with the daily route and unlocks.
extends Control

const ROUTE_SCENE: String = "res://src/scenes/route.tscn"
const SKY: Color = Color("#F6ECD9")     # Cream
const MUTED: Color = Ui.MUTED

var _bus: BusArt
var _guide: GuideScreen
var _settings: SettingsScreen
var _confirm: Control  # "Start over?" before New run replaces a saved run


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = SKY
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var top: VBoxContainer = VBoxContainer.new()
	top.anchor_right = 1.0
	top.anchor_top = 0.12
	top.anchor_bottom = 0.3
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(top)
	var title: Label = Label.new()
	title.text = "Danfo Empire"
	title.theme_type_variation = "Display"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(title)
	var tagline: Label = Label.new()
	tagline.text = "Run a Lagos danfo for one week."
	tagline.add_theme_font_size_override("font_size", 44)
	tagline.add_theme_color_override("font_color", MUTED)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(tagline)

	var street: TextureRect = TextureRect.new()  # the bus waits at a Lagos bus stop
	street.texture = preload("res://assets/art/street.svg")
	street.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	street.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	street.anchor_right = 1.0
	street.anchor_top = 0.3
	street.anchor_bottom = 0.6
	add_child(street)
	_bus = BusArt.new()
	_bus.art_scale = 0.9
	_bus.anchor_left = 0.5
	_bus.anchor_right = 0.5
	_bus.anchor_top = 0.52
	_bus.anchor_bottom = 0.52
	_bus.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_bus.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(_bus)

	var saved: bool = SaveStore.has_run()
	var play_variation: String = ""  # Primary, unless Continue is the main button
	if saved:
		var cont: Button = _button("Continue", 0.64, 72, 190)
		play_variation = "Secondary"
		cont.pressed.connect(_go.bind(cont, true))
	var play: Button = _button("New run" if saved else "Play", 0.8 if saved else 0.78,
		56 if saved else 72, 150 if saved else 190)
	play.theme_type_variation = play_variation
	play.pressed.connect(_confirm_new.bind(play) if saved else _go.bind(play, false))
	# Secondary: the full guide to every mechanic, under the main button.
	_guide = GuideScreen.new()
	var how: Button = _button("How to play", 0.905, 44, 126)
	how.theme_type_variation = "Flat"
	how.pressed.connect(_guide.open)
	add_child(_guide)
	# Settings beside How to play: both small, under the main buttons.
	how.anchor_left = 0.05
	how.anchor_right = 0.5
	_settings = SettingsScreen.new()
	var gear: Button = _button("Settings", 0.905, 44, 126)
	gear.theme_type_variation = "Flat"
	gear.anchor_left = 0.5
	gear.anchor_right = 0.95
	gear.pressed.connect(_settings.open)
	add_child(_settings)


# Android Back (Esc on desktop): closes an open panel, else leaves the game.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()


func _back() -> void:
	if _guide.visible:
		_guide.visible = false
	elif _settings.visible:
		_settings.visible = false
	elif _confirm != null and _confirm.visible:
		_confirm.visible = false
	else:
		get_tree().quit()


# New run with a saved run: one confirm, so a tap never throws a week away.
func _confirm_new(play: Button) -> void:
	if _confirm == null:
		_confirm = ColorRect.new()
		(_confirm as ColorRect).color = Color(Ui.INK, 0.8)
		_confirm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_confirm)
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", Ui.card())
		card.anchor_left = 0.08
		card.anchor_right = 0.92
		card.anchor_top = 0.5
		card.anchor_bottom = 0.5
		card.grow_vertical = Control.GROW_DIRECTION_BOTH
		_confirm.add_child(card)
		var box: VBoxContainer = VBoxContainer.new()
		box.add_theme_constant_override("separation", 28)
		card.add_child(box)
		var title: Label = Ui.label("Start over?", "Title")
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(title)
		var line: Label = Ui.label("Your current run is lost.", "", MUTED)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(line)
		var yes: Button = Ui.button("Start over", "Danger")
		yes.pressed.connect(func() -> void:
			_confirm.visible = false
			SaveStore.clear_run()  # as promised: the old run is gone even if the crew screen is left
			_go(play, false))
		box.add_child(yes)
		var no: Button = Ui.button("Cancel", "Secondary")
		no.pressed.connect(func() -> void: _confirm.visible = false)
		box.add_child(no)
	_confirm.visible = true


func _button(text: String, top: float, font: int, height: int) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", font)
	b.anchor_left = 0.15
	b.anchor_right = 0.85
	b.anchor_top = top
	b.anchor_bottom = top
	b.custom_minimum_size = Vector2(0, height)
	add_child(b)
	return b


# Loading state: the bus pulls out of the park, then the run starts (or resumes).
func _go(pressed: Button, resume: bool) -> void:
	pressed.text = "Loading…"
	if resume:
		SaveStore.load_run()  # if the save is unreadable, the Route scene starts a new run
	for b: Node in get_children():
		if b is Button:
			(b as Button).disabled = true
	var t: Tween = _bus.create_tween()
	t.tween_property(_bus, "position:x", size.x, 0.5).set_ease(Tween.EASE_IN)
	t.tween_callback(get_tree().change_scene_to_file.bind(ROUTE_SCENE))
