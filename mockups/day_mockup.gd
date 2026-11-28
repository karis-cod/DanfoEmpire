extends Node2D
## First-look sketch of the three phases of a Day: Morning, Route, Evening.
## Static design mockup only, nothing is interactive and no game rules live here.
## Drawn in code at the 1080x1920 portrait base size from the brief.
## Design rule: one main action per screen, the minimum to read at a glance.

@export_enum("Morning", "Route", "Evening") var screen := 0

const SW := 1080.0
const SH := 1920.0
const YELLOW := Color("F7C600")
const INK := Color("16130f")
const DARK := Color("221d17")
const CREAM := Color("f6ecd9")
const PAPER := Color("fffaf0")
const SAND := Color("e6d3b3")
const MUTED := Color("7a6a58")
const GOOD := Color("1f7a45")
const BAD := Color("b3261e")
const L := HORIZONTAL_ALIGNMENT_LEFT
const C := HORIZONTAL_ALIGNMENT_CENTER
const R := HORIZONTAL_ALIGNMENT_RIGHT

var font: Font = ThemeDB.fallback_font
var bold := FontVariation.new()
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	bold.base_font = font
	bold.variation_embolden = 0.9
	RenderingServer.set_default_clear_color(Color("0d0c0a"))
	get_viewport().size_changed.connect(_fit)
	_fit()


## Scale the 1080x1920 portrait sketch to fit whatever window it runs in.
func _fit() -> void:
	var vp := get_viewport_rect().size
	var s := minf(vp.x / SW, vp.y / SH)
	scale = Vector2(s, s)
	position = (vp - Vector2(SW, SH) * s) / 2


func _draw() -> void:
	rng.seed = 3
	match screen:
		0: _morning()
		1: _route()
		2: _evening()


# ---------------------------------------------------------------- screens

## Morning: one question, three big answers. Tapping a route starts the day.
func _morning() -> void:
	_sky(0, 1100, Color("7fb3e0"), Color("ffd59a"))
	draw_circle(Vector2(820, 560), 80, Color("fff1c4"))
	_skyline(1000, Color("c9a98a"), Color("f2dfc4"), 300)
	draw_rect(Rect2(0, 980, SW, 120), Color("6d6259"))
	_danfo(Vector2(204, 990), 1.2, "ESE OLUWA")
	_hud("₦12,400", [62, 80, 50])
	_box(Rect2(290, 300, 500, 80), PAPER, 40, true)
	_icon("cloud", Vector2(350, 336), 1.5, INK)
	_txt(Vector2(390, 354), "Rain today: fares up", 32, INK, bold)

	_box(Rect2(0, 1060, SW, 900), CREAM, 48, true)
	_txt(Vector2(0, 1170), "Where to today?", 60, INK, bold, C, SW)
	var routes := [["Yaba", "Short and easy"], ["Oshodi", "Busy: more money, more trouble"], ["Ikorodu", "Long road, more fuel"]]
	for i in 3:
		var r := Rect2(40, 1230 + i * 215, 1000, 190)
		var rt: Array = routes[i]
		_box(r, YELLOW, 32, true)
		_txt(r.position + Vector2(50, 90), rt[0], 60, INK, bold)
		_txt(r.position + Vector2(50, 145), rt[1], 32, INK)
		_txt(r.position + Vector2(0, 112), "›", 90, INK, bold, R, 950)


## Route: one passenger at a time. Read the change, tap notes until it matches.
func _route() -> void:
	_sky(0, 1100, Color("9ccbe8"), Color("fde2b0"))
	_skyline(1030, Color("b39579"), Color("ffeab8"), 320)
	draw_rect(Rect2(0, 1010, SW, 90), Color("b8a58c"))
	draw_rect(Rect2(0, 1006, SW, 10), Color("8d7a62"))
	_hud("₦14,150", [64, 78, 47])
	_pill(Rect2(390, 290, 300, 56), INK, "Stop 2 of 5", SAND)

	# two more waiting at the back, drawn dim so the eye goes to the front one
	_person(Vector2(860, 1010), 0.9, Color("6f7f8f"), Color("4b3a30"), "")
	_person(Vector2(960, 1010), 0.9, Color("7f7468"), Color("4b3a30"), "")
	draw_rect(Rect2(780, 700, 300, 320), Color(0.99, 0.89, 0.69, 0.55))
	_pill(Rect2(810, 640, 220, 54), INK, "+2 waiting", SAND, 26)
	_person(Vector2(470, 1010), 1.45, Color("f4f4f4"), Color("7a4a2e"), "student")
	_bubble(Vector2(470, 545), "Ilupeju, abeg!")

	_box(Rect2(0, 1060, SW, 900), DARK, 48, true)
	_txt(Vector2(60, 1135), "Patience", 28, SAND)
	_box(Rect2(220, 1110, 800, 30), Color("3a342c"), 15)
	_box(Rect2(220, 1110, 800 * 0.6, 30), YELLOW, 15)

	var cp := Rect2(40, 1175, 1000, 300)
	_box(cp, PAPER, 32, true)
	_txt(cp.position + Vector2(0, 65), "Paid ₦500  ·  Fare ₦350", 36, MUTED, font, C, cp.size.x)
	_txt(cp.position + Vector2(0, 165), "Give ₦150", 90, INK, bold, C, cp.size.x)
	_note(Rect2(cp.position + Vector2(355, 205), Vector2(130, 62)), 100, 28)
	_txt(cp.position + Vector2(495, 248), "+", 40, MUTED)
	draw_rect(Rect2(cp.position + Vector2(530, 205), Vector2(130, 62)), MUTED, false, 3)
	_txt(cp.position + Vector2(530, 248), "?", 34, MUTED, bold, C, 130)

	var notes := [50, 100, 200, 500]
	for i in 4:
		_note(Rect2(40 + i * 255, 1510, 235, 230), notes[i], 56)
	_txt(Vector2(0, 1820), "Tap notes to give change", 34, SAND, font, C, SW)


## Evening: one number (profit), what changed, one button.
func _evening() -> void:
	_sky(0, 900, Color("2b1d4a"), Color("e8865a"))
	draw_circle(Vector2(800, 760), 90, Color("ffb070"))
	_skyline(830, Color("3b2a3f"), Color("ffcf6a"), 300)
	draw_rect(Rect2(0, 800, SW, 100), Color("3f3530"))
	_danfo(Vector2(260, 820), 1.0, "MAFO")
	_hud("₦19,800", [68, 71, 44])

	_box(Rect2(0, 860, SW, 1100), CREAM, 48, true)
	_txt(Vector2(0, 970), "Day 1 done!", 56, INK, bold, C, SW)
	_txt(Vector2(0, 1130), "+₦7,400", 130, GOOD, bold, C, SW)
	_txt(Vector2(0, 1190), "profit today", 34, MUTED, font, C, SW)

	var box := Rect2(40, 1240, 1000, 170)
	_box(box, PAPER, 28, true)
	_txt(box.position + Vector2(50, 70), "Earned", 38, INK)
	_txt(box.position + Vector2(50, 70), "₦18,400", 42, GOOD, bold, R, 900)
	_txt(box.position + Vector2(50, 135), "Spent (fuel, dues, fines)", 38, INK)
	_txt(box.position + Vector2(50, 135), "₦11,000", 42, BAD, bold, R, 900)

	var deltas := [["heart", 6], ["bus", -9], ["flag", -6]]
	for i in 3:
		var r := Rect2(40 + i * 340, 1445, 320, 150)
		var dl: Array = deltas[i]
		var d: int = dl[1]
		var col := GOOD if d > 0 else BAD
		_box(r, PAPER, 28, true)
		_icon(dl[0], r.position + Vector2(75, 75), 2.2, INK)
		var tip := r.position + Vector2(160, 52 if d > 0 else 98)
		var base_y := r.position.y + (98.0 if d > 0 else 52.0)
		draw_colored_polygon(PackedVector2Array([tip, Vector2(tip.x - 20, base_y), Vector2(tip.x + 20, base_y)]), col)
		_txt(r.position + Vector2(190, 98), "%+d" % d, 56, col, bold)

	_button(Rect2(40, 1740, 1000, 140), INK, "NEXT DAY", YELLOW)


# ---------------------------------------------------------------- shared pieces

## Always-visible bar: cash, plus the three meters as icon + bar + number.
func _hud(cash: String, meters: Array) -> void:
	_box(Rect2(30, 60, SW - 60, 200), INK, 36, true)
	_txt(Vector2(70, 120), "DAY 1", 30, SAND, bold)
	_txt(Vector2(70, 215), cash, 88, YELLOW, bold)
	var icons := ["heart", "bus", "flag"]
	for i in 3:
		var y := 105.0 + i * 52
		var v: int = meters[i]
		_icon(icons[i], Vector2(620, y), 1.0, YELLOW)
		_box(Rect2(655, y - 11, 280, 22), Color("3a342c"), 11)
		_box(Rect2(655, y - 11, 280 * v / 100.0, 22), YELLOW if v > 30 else BAD, 11)
		_txt(Vector2(945, y + 10), str(v), 28, Color.WHITE, bold, R, 60)


func _box(r: Rect2, bg: Color, radius := 28, shadow := false, border := Color(0, 0, 0, 0), bw := 0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	if shadow:
		sb.shadow_color = Color(0, 0, 0, 0.22)
		sb.shadow_size = 12
		sb.shadow_offset = Vector2(0, 6)
	draw_style_box(sb, r)


func _txt(pos: Vector2, s: String, size: int, col := INK, f: Font = null, align := L, width := -1.0) -> void:
	draw_string(f if f else font, pos, s, align, width, size, col)


func _pill(r: Rect2, bg: Color, s: String, fg: Color, size := 30) -> void:
	_box(r, bg, int(r.size.y / 2))
	_txt(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + size * 0.36), s, size, fg, bold, C, r.size.x)


func _button(r: Rect2, bg: Color, s: String, fg: Color) -> void:
	_box(r, bg, 30, true)
	_txt(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 18), s, 50, fg, bold, C, r.size.x)


func _note(r: Rect2, value: int, size: int) -> void:
	var cols := {50: Color("4f8f86"), 100: Color("9a5b8a"), 200: Color("5f8a3a"), 500: Color("3e6fb0")}
	var col: Color = cols[value]
	_box(r, col, 18, true)
	_box(r.grow(-8), Color(0, 0, 0, 0), 12, false, col.lightened(0.35), 3)
	_txt(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + size * 0.36), "₦%d" % value, size, Color.WHITE, bold, C, r.size.x)


func _bubble(anchor: Vector2, s: String) -> void:
	var w := bold.get_string_size(s, L, -1, 40).x
	var r := Rect2(anchor.x - w / 2 - 30, anchor.y - 120, w + 60, 86)
	draw_colored_polygon(PackedVector2Array([Vector2(anchor.x - 16, r.end.y - 2), Vector2(anchor.x + 16, r.end.y - 2), Vector2(anchor.x, anchor.y)]), PAPER)
	_box(r, PAPER, 26, true)
	_txt(Vector2(r.position.x, r.position.y + 58), s, 40, INK, bold, C, r.size.x)


func _sky(y0: float, y1: float, top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(SW, y0), Vector2(SW, y1), Vector2(0, y1)]), PackedColorArray([top, top, bottom, bottom]))


func _skyline(base_y: float, col: Color, lit: Color, hmax: float) -> void:
	var x := -20.0
	while x < SW:
		var w := rng.randf_range(70, 150)
		var h := rng.randf_range(hmax * 0.35, hmax)
		draw_rect(Rect2(x, base_y - h, w - 6, h), col)
		var wy := base_y - h + 18
		while wy < base_y - 30:
			var wx := x + 14
			while wx < x + w - 30:
				if rng.randf() < 0.45:
					draw_rect(Rect2(wx, wy, 12, 16), lit)
				wx += 26
			wy += 30
		x += w


func _danfo(p: Vector2, s: float, slogan: String) -> void:
	draw_set_transform(p, 0, Vector2(s, s))
	draw_rect(Rect2(40, -262, 440, 10), INK)
	for x: float in [70.0, 260.0, 450.0]:
		draw_line(Vector2(x, -252), Vector2(x, -238), INK, 6)
	_box(Rect2(0, -240, 560, 212), YELLOW, 34, true)
	for i in 4:
		draw_rect(Rect2(30 + i * 108, -215, 92, 72), Color("2c3e50"))
		draw_line(Vector2(42 + i * 108, -160), Vector2(80 + i * 108, -208), Color(1, 1, 1, 0.25), 6)
	draw_colored_polygon(PackedVector2Array([Vector2(470, -215), Vector2(522, -215), Vector2(552, -143), Vector2(470, -143)]), Color("2c3e50"))
	draw_rect(Rect2(0, -132, 560, 16), INK)
	draw_rect(Rect2(0, -108, 560, 7), INK)
	draw_rect(Rect2(372, -140, 84, 108), INK, false, 3)
	_txt(Vector2(165, -54), slogan, 36, INK, bold)
	draw_rect(Rect2(-6, -42, 572, 14), Color("3b3b3b"))
	draw_circle(Vector2(548, -72), 12, Color("fff3b0"))
	for x: float in [110.0, 450.0]:
		draw_circle(Vector2(x, -28), 42, INK)
		draw_circle(Vector2(x, -28), 18, Color("9a9a9a"))
	draw_set_transform(Vector2.ZERO)


func _person(feet: Vector2, s: float, shirt: Color, skin: Color, kind: String) -> void:
	draw_set_transform(feet, 0, Vector2(s, s))
	var pants := Color("2d2a3a")
	draw_line(Vector2(-14, -95), Vector2(-15, 0), pants, 20)
	draw_line(Vector2(14, -95), Vector2(15, 0), pants, 20)
	if kind == "student":
		_box(Rect2(-58, -205, 30, 95), Color("3b6ea5"), 10)
	draw_line(Vector2(-40, -190), Vector2(-50, -110), shirt.darkened(0.15), 16)
	draw_line(Vector2(40, -190), Vector2(50, -110), shirt.darkened(0.15), 16)
	_box(Rect2(-42, -215, 84, 130), shirt, 30)
	draw_circle(Vector2(0, -250), 36, skin)
	draw_circle(Vector2(-12, -254), 4, INK)
	draw_circle(Vector2(12, -254), 4, INK)
	if kind == "student":
		_box(Rect2(-36, -296, 72, 22), Color("3b6ea5"), 8)
		draw_rect(Rect2(-6, -200, 12, 50), Color("3b6ea5"))
		draw_rect(Rect2(46, -124, 34, 18), Color("3e6fb0"))  # the ₦500 note in hand
	draw_set_transform(Vector2.ZERO)


func _icon(kind: String, c: Vector2, s := 1.0, col := YELLOW) -> void:
	match kind:
		"heart":
			draw_circle(c + Vector2(-7, -4) * s, 8 * s, col)
			draw_circle(c + Vector2(7, -4) * s, 8 * s, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-14.6, -1) * s, c + Vector2(14.6, -1) * s, c + Vector2(0, 14) * s]), col)
		"bus":
			_box(Rect2(c + Vector2(-17, -13) * s, Vector2(34, 21) * s), col, int(5 * s))
			draw_rect(Rect2(c + Vector2(-13, -9) * s, Vector2(26, 7) * s), INK if col != INK else CREAM)
			draw_circle(c + Vector2(-9, 9) * s, 4.5 * s, col)
			draw_circle(c + Vector2(9, 9) * s, 4.5 * s, col)
		"flag":
			draw_line(c + Vector2(-10, -16) * s, c + Vector2(-10, 16) * s, col, 3 * s)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -16) * s, c + Vector2(14, -9) * s, c + Vector2(-10, -2) * s]), col)
		"cloud":
			draw_circle(c + Vector2(-8, -4) * s, 9 * s, col)
			draw_circle(c + Vector2(5, -7) * s, 11 * s, col)
			draw_rect(Rect2(c + Vector2(-17, -4) * s, Vector2(32, 9) * s), col)
			for x: float in [-10.0, 0.0, 10.0]:
				draw_line(c + Vector2(x, 9) * s, c + Vector2(x - 3, 17) * s, col, 2.5 * s)
