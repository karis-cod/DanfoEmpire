# Placeholder danfo: yellow body, black stripes, windows, wheels. Flat shapes, one draw pass.
# Centred on the control; art_scale shrinks it (minimum size follows).
class_name BusArt
extends Control

const INK: Color = Color("#16130F")
const SAND: Color = Color("#E6D3B3")
const YELLOW: Color = Color("#F7C600")
const BODY: Vector2 = Vector2(760, 380)

var art_scale: float = 1.0:
	set(value):
		art_scale = value
		custom_minimum_size = BODY * value
		queue_redraw()


func _ready() -> void:
	art_scale = art_scale


func _draw() -> void:
	draw_set_transform(size / 2, 0.0, Vector2(art_scale, art_scale))
	_box(Rect2(-380, -190, 760, 300), YELLOW, 40)
	for i: int in 4:
		_box(Rect2(-330 + i * 170, -150, 140, 110), SAND, 12)
	_box(Rect2(-380, -20, 760, 24), INK, 0)
	_box(Rect2(-380, 30, 760, 24), INK, 0)
	for x: int in [-195, 225]:
		draw_circle(Vector2(x, 125), 55, INK)


func _box(r: Rect2, color: Color, radius: int) -> void:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	draw_style_box(sb, r)
