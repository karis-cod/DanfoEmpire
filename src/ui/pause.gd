# Pause (screen 10): Resume, Settings, How to play, Main menu. Opened by the pause
# button in the top bar or Android Back (Esc on desktop). Pauses the whole tree, so
# patience, trips and tweens all stop. Main menu keeps the run: it is saved at every stop,
# card and evening, so Continue picks it up (decided 4 Dec, no "Quit run?" needed).
class_name PauseScreen
extends Control

signal back_requested  # Back while closed: the Route scene decides (open pause, or leave)

const MAIN_MENU: String = "res://src/ui/main_menu.tscn"
const PAPER: Color = Color("#FFFAF0")
const INK: Color = Color("#16130F")

var _guide: GuideScreen
var _settings: SettingsScreen


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(INK, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", Ui.card(PAPER, 40))
	card.anchor_left = 0.08
	card.anchor_right = 0.92
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(card)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 28)
	card.add_child(box)
	var title: Label = Ui.label("Paused", "Headline")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var settings: Button = Ui.button("Settings", "Secondary")
	settings.pressed.connect(func() -> void: _settings.open())
	box.add_child(settings)
	var how: Button = Ui.button("How to play", "Secondary")
	how.pressed.connect(func() -> void: _guide.open())
	box.add_child(how)
	var menu: Button = Ui.button("Main menu", "Flat")
	menu.pressed.connect(_to_menu)
	box.add_child(menu)
	var resume: Button = Ui.button("Resume", "", 180)  # the main action, at the bottom
	resume.add_theme_font_size_override("font_size", Ui.TITLE)
	resume.pressed.connect(close)
	box.add_child(resume)
	_guide = GuideScreen.new()
	_guide.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_guide)
	_settings = SettingsScreen.new()
	add_child(_settings)
	visible = false


func open() -> void:
	visible = true
	get_tree().paused = true


func close() -> void:
	visible = false
	get_tree().paused = false


func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU)


# Android Back (and Esc on desktop): closes the guide, then the pause, else asks the Route.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


func _back() -> void:
	if _guide.visible:
		_guide.visible = false
	elif _settings.visible:
		_settings.visible = false
	elif visible:
		close()
	else:
		back_requested.emit()
