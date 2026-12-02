# Event card (screen 5): one situation with an icon and 2 or 3 choices, then the result
# and Continue. Sits below the top bar inside the Route scene; calls Events.choose per tap.
class_name EventCard
extends Control

const INK: Color = Color("#16130F")
const MUTED: Color = Color("#7A6A58")
const PAPER: Color = Color("#FFFAF0")
const GOOD: Color = Color("#1F7A45")
const BAD: Color = Color("#B3261E")
const MARGIN: int = 32
const EFFECT_ORDER: Array[String] = ["cash", "goodwill", "bus", "park"]
const EFFECT_NAMES: Dictionary = {"cash": "Cash", "goodwill": "Goodwill", "bus": "Bus", "park": "Park"}

var events: Events
var _card: Dictionary = {}
var _box: VBoxContainer
var _panel: PanelContainer
var _holder: Control


func _ready() -> void:
	anchor_right = 1.0
	anchor_top = 0.16
	anchor_bottom = 1.0
	var dim: ColorRect = ColorRect.new()  # also blocks taps on the Route screen below
	dim.color = Color(INK, 0.85)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	# The slide-in moves this empty holder, never the panel: moving a panel whose
	# text is not laid out yet locks in a wrong height and pushes the buttons off screen.
	_holder = Control.new()
	_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_holder)
	_panel = PanelContainer.new()  # Paper panel from the theme
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MARGIN)
	_holder.add_child(_panel)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 28)
	_panel.add_child(_box)
	visible = false
	EventBus.event_card_shown.connect(_on_shown)
	EventBus.event_choice_made.connect(_on_choice_made)
	EventBus.run_ended.connect(func(_r: String) -> void: visible = false)


func _on_shown(_card_id: String) -> void:
	_card = events.current
	_head()
	_box.add_child(_label(str(_card["text"]), 48, MUTED))
	for l: Dictionary in events.boosted_by(_card):  # show the player their meter did this
		var m: String = str(l["meter"])
		_box.add_child(_label("%s %d (%s) made this more likely" % [GameState.METER_NAMES[m],
			int(GameState.get(m)), str(l["name"]).to_lower()], 40, BAD))
	_spacer()
	var choices: Array = _card["choices"] as Array
	for i: int in events.visible_choices():
		var b: Button = Button.new()
		b.text = str((choices[i] as Dictionary)["label"])
		var needs: String = str((choices[i] as Dictionary).get("needs_upgrade", ""))
		if needs != "":  # an upgrade's own choice: green, and says which upgrade
			var level: int = GameState.upgrade_level(needs)
			b.text += ("\nSpare tyres: %d" % level) if needs == "spare_tyre" else \
				"\n%s · level %d" % [Data.find("upgrades", "upgrades", needs)["name"], level]
			var sb: StyleBoxFlat = StyleBoxFlat.new()
			sb.bg_color = GOOD
			sb.set_corner_radius_all(16)
			for state: String in ["normal", "hover", "pressed", "focus"]:
				b.add_theme_stylebox_override(state, sb)
			for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
				b.add_theme_color_override(state, PAPER)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 160)
		b.add_theme_font_size_override("font_size", 48)
		if not events.can_afford(i):
			b.disabled = true
			b.text += "\nNot enough cash"
		b.pressed.connect(events.choose.bind(i))
		_box.add_child(b)
	visible = true
	# Slide up from below and fade in.
	_holder.position.y = size.y / 3
	_holder.modulate.a = 0.0
	var t: Tween = _holder.create_tween().set_parallel()
	t.tween_property(_holder, "position:y", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_holder, "modulate:a", 1.0, 0.2)


func _on_choice_made(card_id: String, _choice_index: int, effects: Dictionary) -> void:
	if card_id == "" or GameState.ended_reason != "":
		visible = false
		return
	_head()
	_box.add_child(_label(events.last_result, 48, INK))
	for key: String in EFFECT_ORDER:
		var v: int = int(effects.get(key, 0))
		if v != 0:
			var amount: String = ("₦%d" if key == "cash" else "%d") % absi(v)
			_box.add_child(_label("%s  %s" % [EFFECT_NAMES[key], ("▲ +" if v > 0 else "▼ −") + amount],
				52, GOOD if v > 0 else BAD))
	if events.last_upgrade != "":
		var u: Dictionary = Data.find("upgrades", "upgrades", events.last_upgrade)
		_box.add_child(_label("Your %s came through!" % str(u["name"]).to_lower(), 48, GOOD))
		if events.last_upgrade == "spare_tyre":
			_box.add_child(_label("Spare tyres left: %d" % GameState.upgrade_level("spare_tyre"), 40, MUTED))
	_spacer()
	var next: Button = Button.new()
	next.text = "Continue"
	next.custom_minimum_size = Vector2(0, 190)
	next.pressed.connect(func() -> void: visible = false)
	_box.add_child(next)


# Clears the card and adds the icon and title.
func _head() -> void:
	for c: Node in _box.get_children():
		c.queue_free()
	var icon: IconArt = IconArt.new(str(_card["icon"]), 260)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(icon)
	_box.add_child(_label(str(_card["title"]), 72, INK))


func _spacer() -> void:
	var s: Control = Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(s)


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
