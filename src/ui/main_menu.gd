# Main menu: logo, a placeholder danfo, and Play in the thumb zone.
# Later states (Continue, daily played, unlock badge) come with saves and the daily route.
extends Control

const ROUTE_SCENE: String = "res://src/scenes/route.tscn"
const SKY: Color = Color("#F6ECD9")     # Cream
const MUTED: Color = Color("#7A6A58")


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
	title.add_theme_font_size_override("font_size", 120)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(title)
	var tagline: Label = Label.new()
	tagline.text = "Run a Lagos danfo for one week."
	tagline.add_theme_font_size_override("font_size", 44)
	tagline.add_theme_color_override("font_color", MUTED)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(tagline)

	var bus: BusArt = BusArt.new()
	bus.anchor_left = 0.5
	bus.anchor_right = 0.5
	bus.anchor_top = 0.48
	bus.anchor_bottom = 0.48
	bus.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bus.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(bus)

	var play: Button = Button.new()
	play.text = "Play"
	play.add_theme_font_size_override("font_size", 72)
	play.anchor_left = 0.15
	play.anchor_right = 0.85
	play.anchor_top = 0.78
	play.anchor_bottom = 0.78
	play.custom_minimum_size = Vector2(0, 190)
	play.pressed.connect(func() -> void:
		# Loading state: the bus pulls out of the park, then the run starts.
		play.disabled = true
		play.text = "Loading…"
		var t: Tween = bus.create_tween()
		t.tween_property(bus, "position:x", size.x, 0.5).set_ease(Tween.EASE_IN)
		t.tween_callback(get_tree().change_scene_to_file.bind(ROUTE_SCENE)))
	add_child(play)
