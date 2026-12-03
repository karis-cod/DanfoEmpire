# Settings (screen 8): Sound and High contrast, each one tap to toggle, then Back.
# Opened from the main menu and the Pause menu (works while the game is paused).
# Changes go out as settings_changed; SaveStore saves them, AudioBus and Contrast apply them.
class_name SettingsScreen
extends Control

const CREAM: Color = Color("#F6ECD9")

var _sound: Button
var _contrast: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = CREAM
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin: MarginContainer = Ui.margins(self, 96 + Ui.safe(self).x)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 28)
	margin.add_child(col)
	col.add_child(Ui.label("Settings", "Headline"))
	_sound = _toggle("sound", true)
	col.add_child(_sound)
	_contrast = _toggle("high_contrast", false)
	col.add_child(_contrast)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	var back: Button = Ui.button("Back", "", 170)
	back.add_theme_font_size_override("font_size", Ui.TITLE)
	back.pressed.connect(func() -> void: visible = false)
	col.add_child(back)
	visible = false


func open() -> void:
	_show()
	visible = true


# One big button per setting: its name and On / Off, never colour alone.
func _toggle(key: String, fallback: bool) -> Button:
	var b: Button = Ui.button("", "Secondary", 150)
	b.pressed.connect(func() -> void:
		EventBus.settings_changed.emit(key, not bool(SaveStore.get_setting(key, fallback)))
		_show())
	return b


func _show() -> void:
	_sound.text = "Sound: " + ("On" if bool(SaveStore.get_setting("sound", true)) else "Off")
	_contrast.text = "High contrast: " + ("On" if bool(SaveStore.get_setting("high_contrast", false)) else "Off")
