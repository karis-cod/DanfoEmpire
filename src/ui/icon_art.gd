# Flat placeholder icons drawn with shapes: event card art and meter icons.
# Drawn on a 100x100 grid, scaled to fit the control. One draw pass, no textures.
class_name IconArt
extends Control

const ICONS: Array[String] = [
	"goodwill", "bus", "park", "rain", "fuel", "tout", "officer", "breakdown", "crowd",
	"dispute", "bag", "rival", "roadblock", "friend", "radio",
	"preacher", "hawker", "sick", "flood", "pothole", "tyre", "phone",
]
const INK: Color = Color("#16130F")
const SAND: Color = Color("#E6D3B3")
const PAPER: Color = Color("#FFFAF0")
const MUTED: Color = Color("#7A6A58")
const YELLOW: Color = Color("#F7C600")
const GOOD: Color = Color("#1F7A45")
const BAD: Color = Color("#B3261E")
const BLUE: Color = Color("#1D4ED8")
const PURPLE: Color = Color("#6D28D9")
const SKIN: Color = Color("#8D5A3B")

var icon: String = "":
	set(value):
		icon = value
		queue_redraw()


func _init(icon_name: String = "", side: float = 64.0) -> void:
	icon = icon_name
	custom_minimum_size = Vector2(side, side)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var s: float = minf(size.x, size.y) / 100.0
	draw_set_transform((size - Vector2(100, 100) * s) / 2, 0.0, Vector2(s, s))
	match icon:
		"goodwill":
			draw_circle(Vector2(33, 40), 20, BAD)
			draw_circle(Vector2(67, 40), 20, BAD)
			draw_colored_polygon(PackedVector2Array([Vector2(14, 46), Vector2(86, 46), Vector2(50, 86)]), BAD)
		"bus":
			_bus(Vector2(50, 50), 1.0)
		"park":
			_rect(Rect2(18, 10, 8, 82), MUTED, 2)  # pole: visible on Ink and on Paper
			draw_colored_polygon(PackedVector2Array([Vector2(26, 12), Vector2(88, 28), Vector2(26, 48)]), YELLOW)
		"rain":
			for x: int in [32, 50, 68]:
				draw_line(Vector2(x, 62), Vector2(x - 6, 84), BLUE, 6)
			draw_circle(Vector2(34, 44), 16, MUTED)
			draw_circle(Vector2(54, 34), 22, MUTED)
			draw_circle(Vector2(72, 46), 14, MUTED)
			_rect(Rect2(30, 42, 46, 18), MUTED, 8)
		"fuel":
			_rect(Rect2(26, 30, 48, 60), BAD, 8)
			_rect(Rect2(34, 16, 22, 14), INK, 4)
			draw_line(Vector2(70, 36), Vector2(86, 18), INK, 8)
			_rect(Rect2(36, 50, 28, 6), PAPER, 2)
		"tout":
			_person(Vector2(50, 60), YELLOW)
			draw_line(Vector2(68, 50), Vector2(84, 26), SKIN, 8)
		"officer":
			_person(Vector2(50, 60), BLUE)
			_rect(Rect2(34, 22, 32, 10), INK, 3)
			_rect(Rect2(46, 50, 8, 8), YELLOW, 2)
		"breakdown":
			draw_circle(Vector2(40, 26), 10, MUTED)
			draw_circle(Vector2(54, 16), 13, MUTED)
			_bus(Vector2(50, 66), 0.75)
		"crowd":
			_person(Vector2(26, 64), GOOD, 0.7)
			_person(Vector2(74, 64), PURPLE, 0.7)
			_person(Vector2(50, 60), YELLOW, 0.85)
		"dispute":
			_rect(Rect2(10, 30, 46, 28), GOOD, 4)
			_rect(Rect2(44, 48, 46, 28), PURPLE, 4)
			draw_string(ThemeDB.fallback_font, Vector2(38, 28), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, BAD)
		"bag":
			draw_arc(Vector2(50, 40), 16, PI, TAU, 16, INK, 6)
			_rect(Rect2(22, 40, 56, 44), MUTED, 8)
			_rect(Rect2(44, 52, 12, 8), YELLOW, 2)
		"rival":
			_person(Vector2(40, 60), GOOD)
			draw_colored_polygon(PackedVector2Array([Vector2(56, 34), Vector2(88, 20), Vector2(88, 56)]), BAD)
		"roadblock":
			_rect(Rect2(22, 60, 8, 28), INK, 0)
			_rect(Rect2(70, 60, 8, 28), INK, 0)
			_rect(Rect2(10, 40, 80, 22), PAPER, 4)
			for x: int in [18, 42, 66]:
				draw_colored_polygon(PackedVector2Array([Vector2(x, 40), Vector2(x + 12, 40), Vector2(x + 4, 62), Vector2(x - 8, 62)]), BAD)
		"friend":
			_person(Vector2(50, 60), GOOD)
			draw_circle(Vector2(76, 30), 7, BAD)
			draw_circle(Vector2(86, 30), 7, BAD)
			draw_colored_polygon(PackedVector2Array([Vector2(70, 33), Vector2(92, 33), Vector2(81, 46)]), BAD)
		"radio":
			draw_line(Vector2(30, 34), Vector2(70, 12), INK, 4)
			_rect(Rect2(12, 34, 76, 50), INK, 10)
			draw_circle(Vector2(34, 59), 15, YELLOW)
			_rect(Rect2(56, 46, 24, 8), SAND, 2)
			_rect(Rect2(56, 62, 24, 8), SAND, 2)
		"preacher":
			_person(Vector2(46, 62), PAPER.darkened(0.15))
			_rect(Rect2(62, 40, 24, 30), INK, 3)  # the book
			_rect(Rect2(72, 44, 4, 22), YELLOW, 0)
			draw_line(Vector2(30, 46), Vector2(18, 24), SKIN, 8)  # raised hand
		"hawker":
			_person(Vector2(50, 70), GOOD, 0.85)
			_rect(Rect2(24, 18, 52, 12), MUTED, 4)  # tray on the head
			for x: int in [30, 44, 58]:
				_rect(Rect2(x, 10, 10, 9), BLUE, 3)  # pure water sachets
		"sick":
			_person(Vector2(40, 66), PURPLE, 0.85)
			_rect(Rect2(64, 22, 28, 10), BAD, 2)  # red cross
			_rect(Rect2(73, 13, 10, 28), BAD, 2)
		"flood":
			_bus(Vector2(50, 42), 0.7)
			_rect(Rect2(4, 52, 92, 40), BLUE, 6)
			for x: int in [14, 40, 66]:
				draw_arc(Vector2(x + 8, 56), 8, PI, TAU, 8, PAPER, 3)
		"pothole":
			_rect(Rect2(4, 40, 92, 44), MUTED, 6)  # road
			draw_circle(Vector2(50, 62), 18, INK)
			draw_circle(Vector2(36, 60), 10, INK)
			draw_circle(Vector2(64, 64), 11, INK)
		"tyre":
			draw_circle(Vector2(50, 54), 34, INK)
			draw_circle(Vector2(50, 54), 14, SAND)
			draw_line(Vector2(66, 20), Vector2(78, 6), MUTED, 5)  # the nail
			_rect(Rect2(14, 82, 72, 8), INK, 3)  # flat bottom
		"phone":
			_rect(Rect2(30, 8, 40, 84), INK, 8)
			_rect(Rect2(35, 16, 30, 60), BLUE, 3)
			draw_circle(Vector2(50, 84), 4, SAND)
			for r: int in [10, 18]:
				draw_arc(Vector2(76, 30), r, -PI / 3, PI / 3, 8, BAD, 3)  # ringing


func _person(foot: Vector2, shirt: Color, k: float = 1.0) -> void:
	_rect(Rect2(foot + Vector2(-20, -18) * k, Vector2(40, 46) * k), shirt, int(12 * k))
	draw_circle(foot + Vector2(0, -30) * k, 14 * k, SKIN)


func _bus(centre: Vector2, k: float) -> void:
	_rect(Rect2(centre + Vector2(-42, -24) * k, Vector2(84, 40) * k), YELLOW, int(8 * k))
	for i: int in 3:
		_rect(Rect2(centre + Vector2(-34 + i * 24, -18) * k, Vector2(18, 14) * k), SAND, 2)
	_rect(Rect2(centre + Vector2(-42, 2) * k, Vector2(84, 5) * k), INK, 0)
	for x: int in [-24, 24]:
		draw_circle(centre + Vector2(x, 18) * k, 9 * k, INK)


func _rect(r: Rect2, color: Color, radius: int) -> void:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	draw_style_box(sb, r)
