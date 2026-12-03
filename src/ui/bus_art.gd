# The danfo, side view: three SVG layers from assets/art (own art). The body and the
# stripes are white so the paint job tints them; the detail layer (glass, wheels, outline)
# goes on top, then the paint job's slogan in the Danfo font. Three draw calls.
# Centred on the control; art_scale shrinks it. Longer buses (data/crew.json "length")
# are drawn bigger. Shows the run's bus and paint unless bus_id / paint_id are set.
class_name BusArt
extends Control

const ART: Vector2 = Vector2(900, 420)
const BODY: Texture2D = preload("res://assets/art/bus_body.svg")
const STRIPES: Texture2D = preload("res://assets/art/bus_stripes.svg")
const DETAIL: Texture2D = preload("res://assets/art/bus_detail.svg")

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
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resize()


func _resize() -> void:
	custom_minimum_size = ART * art_scale * _length()
	queue_redraw()


func _length() -> float:
	var id: String = bus_id if bus_id != "" else GameState.bus_type
	return float(Data.find("crew", "buses", id).get("length", 1.0)) if Data.has("crew", "buses", id) else 1.0


func _draw() -> void:
	var id: String = paint_id if paint_id != "" else GameState.paint
	var paint: Dictionary = Data.find("upgrades", "paints", id) if Data.has("upgrades", "paints", id) else {}
	var k: float = art_scale * _length()
	var rect: Rect2 = Rect2((size - ART * k) / 2, ART * k)
	var stripe: Color = Color(str(paint.get("stripe", "#16130F")))
	draw_texture_rect(BODY, rect, false, Color(str(paint.get("body", "#F7C600"))))
	draw_texture_rect(STRIPES, rect, false, stripe)
	draw_texture_rect(DETAIL, rect, false)
	var slogan: String = str(paint.get("slogan", ""))
	if slogan != "":  # painted along the side, between the windows and the stripes
		draw_string(Ui.display_font(), rect.position + Vector2(60, 240) * k, slogan,
			HORIZONTAL_ALIGNMENT_CENTER, 420 * k, int(52 * k), stripe)
