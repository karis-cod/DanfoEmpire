# Small feedback animations shared by the screens: number pops, punch, shake, pulse.
# Numbers come from data/game.json "juice".
class_name Juice
extends RefCounted


# Floating text (e.g. "+₦350") that rises from a point and fades out.
static func pop(parent: Control, text: String, color: Color, at: Vector2, font_size: int = 56) -> void:
	var cfg: Dictionary = Data.game()["juice"] as Dictionary
	var l: Label = Label.new()
	l.text = text
	l.top_level = true  # not laid out by containers
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color("#16130F"))
	l.add_theme_constant_override("outline_size", 10)
	parent.add_child(l)
	l.global_position = at
	var t: Tween = l.create_tween().set_parallel()
	t.tween_property(l, "global_position:y", at.y - float(cfg["pop_rise_px"]), float(cfg["pop_seconds"])) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(l, "modulate:a", 0.0, float(cfg["pop_seconds"])).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(l.queue_free)


# Quick grow-and-settle, for a number that just changed.
static func punch(c: Control, amount: float = 1.25) -> void:
	c.pivot_offset = c.size / 2
	var t: Tween = c.create_tween()
	t.tween_property(c, "scale", Vector2(amount, amount), 0.07)
	t.tween_property(c, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Side-to-side shake, for a loss. Ends exactly where it started, even if shaken twice.
static func shake(c: Control) -> void:
	var px: float = float((Data.game()["juice"] as Dictionary)["shake_px"])
	var x0: float = float(c.get_meta("shake_x0", c.position.x))
	c.set_meta("shake_x0", x0)
	var t: Tween = c.create_tween()
	for x: float in [px, -px, px * 0.6, -px * 0.6, 0.0]:
		t.tween_property(c, "position:x", x0 + x, 0.04)
	t.tween_callback(c.remove_meta.bind("shake_x0"))


# Brief colour flash, for a meter that moved.
static func flash(c: CanvasItem, color: Color) -> void:
	var t: Tween = c.create_tween()
	t.tween_property(c, "modulate", color, 0.08)
	t.tween_property(c, "modulate", Color.WHITE, 0.3)


# Endless soft blink, for a meter in danger. Returns the tween so it can be stopped.
static func pulse(c: CanvasItem) -> Tween:
	var t: Tween = c.create_tween().set_loops()
	t.tween_property(c, "modulate:a", 0.35, 0.35)
	t.tween_property(c, "modulate:a", 1.0, 0.35)
	return t
