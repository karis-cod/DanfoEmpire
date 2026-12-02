# Placeholder danfo: body, two stripes, windows, wheels, and the paint job's slogan.
# Flat shapes, one draw pass. Centred on the control; art_scale shrinks it (minimum size follows).
# Shows the run's bus and paint (GameState) unless bus_id / paint_id are set (Crew screen previews).
class_name BusArt
extends Control

const INK: Color = Color("#16130F")
const SAND: Color = Color("#E6D3B3")
const BODY: Vector2 = Vector2(760, 380)

var art_scale: float = 1.0:
	set(value):
		art_scale = value
		_resize()
var bus_id: String = "":
	set(value):
		bus_id = value
		_resize()
var paint_id: String = "":
	set(value):
		paint_id = value
		queue_redraw()


func _ready() -> void:
	_resize()


func _resize() -> void:
	custom_minimum_size = Vector2(BODY.x * _length(), BODY.y) * art_scale
	queue_redraw()


func _length() -> float:
	var id: String = bus_id if bus_id != "" else GameState.bus_type
	return float(Data.find("crew", "buses", id).get("length", 1.0)) if Data.has("crew", "buses", id) else 1.0


func _draw() -> void:
	var id: String = paint_id if paint_id != "" else GameState.paint
	var paint: Dictionary = Data.find("upgrades", "paints", id) if Data.has("upgrades", "paints", id) else {}
	var body: Color = Color(str(paint.get("body", "#F7C600")))
	var stripe: Color = Color(str(paint.get("stripe", "#16130F")))
	var w: float = BODY.x * _length()
	draw_set_transform(size / 2, 0.0, Vector2(art_scale, art_scale))
	_box(Rect2(-w / 2, -190, w, 300), body, 40)
	var windows: int = int(round(4 * _length()))
	var gap: float = (w - 100) / windows
	for i: int in windows:
		_box(Rect2(-w / 2 + 50 + i * gap, -150, gap - 30, 110), SAND, 12)
	_box(Rect2(-w / 2, -20, w, 24), stripe, 0)
	_box(Rect2(-w / 2, 30, w, 24), stripe, 0)
	var slogan: String = str(paint.get("slogan", ""))
	if slogan != "":
		draw_string(ThemeDB.fallback_font, Vector2(-w / 2, 100), slogan, HORIZONTAL_ALIGNMENT_CENTER, w, 40, stripe)
	for x: float in [-w / 2 + 185, w / 2 - 155]:
		draw_circle(Vector2(x, 125), 55, INK)


func _box(r: Rect2, color: Color, radius: int) -> void:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	draw_style_box(sb, r)
