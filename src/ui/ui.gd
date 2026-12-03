# The "Sign-writer" look in one place: palette, type scale, radii, and the theme every
# screen uses (docs/research/ui-overhaul.md). tools/build_theme.gd saves theme() to
# src/ui/theme.tres (the project's default theme), so screens set theme_type_variation
# instead of building their own styles. Sizes are px at the 1080x1920 base.
class_name Ui
extends RefCounted

# Palette (docs/DESIGN.md) plus the three contrast fixes from the research.
const YELLOW: Color = Color("#F7C600")
const INK: Color = Color("#16130F")
const DARK: Color = Color("#221D17")
const CREAM: Color = Color("#F6ECD9")
const PAPER: Color = Color("#FFFAF0")
const SAND: Color = Color("#E6D3B3")
const MUTED: Color = Color("#6A5B4A")       # darkened: 4.5:1 on Cream
const GOOD: Color = Color("#1F7A45")
const BAD: Color = Color("#B3261E")
const GOOD_LIGHT: Color = Color("#5BD69A")  # gains on Ink / Dark
const BAD_LIGHT: Color = Color("#FF7A6B")   # losses on Ink / Dark
const NOTE_COLOURS: Array[Color] = [Color("#0F766E"), Color("#6D28D9"), Color("#15803D"), Color("#1D4ED8")]

# Type scale: Danfo for big moments, Baloo 2 for everything else.
const DISPLAY: int = 120
const HEADLINE: int = 88
const TITLE: int = 64
const BUTTON: int = 52
const BODY: int = 44
const LABEL: int = 38
const CAPTION: int = 36

const EDGE: int = 8          # the darker bottom edge that makes buttons look raised
const OUTLINE: int = 3
const TAP: int = 132         # minimum touch target (48dp)

const HUD_H: int = 236       # the top bar's height below the safe area
const GUTTER: int = 48       # side margin
const SCROLL_DEADZONE: int = 40  # a drag shorter than this is still a tap
const LOCKED: Color = Color(0.75, 0.75, 0.75, 0.5)  # modulate for art and names you cannot have yet

const DANFO: FontFile = preload("res://assets/fonts/Danfo.ttf")
const BALOO: FontFile = preload("res://assets/fonts/Baloo2.ttf")


# Notch (top) and gesture bar (bottom) in base pixels. Phones only: a desktop window has none.
# Reads the root window, not the node, so it is right before the node is in the scene.
# Desktop test: `-- --safe=120,60` pretends there is a 120 px notch and a 60 px gesture bar.
static func safe(_node: Control = null) -> Vector2i:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--safe="):
			var parts: PackedStringArray = arg.trim_prefix("--safe=").split(",")
			return Vector2i(parts[0].to_int(), parts[1].to_int() if parts.size() > 1 else 0)
	var screen: Vector2i = DisplayServer.screen_get_size()
	var area: Rect2i = DisplayServer.get_display_safe_area()
	if not OS.has_feature("mobile") or screen.y <= 0 or area.size.y <= 0:
		return Vector2i.ZERO
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var k: float = root.get_visible_rect().size.y / float(screen.y)
	return Vector2i(int(area.position.y * k), int((screen.y - area.end.y) * k))


# Finger scrolling for a ScrollContainer full of buttons and panels: they pass the touch on
# (a Button stops it by default, so the list never saw the drag), now and for items added
# later. Sliders keep theirs. The dead zone keeps a tap a tap; Godot cancels a button press
# once a scroll starts.
static func touch_scroll(scroll: ScrollContainer) -> void:
	scroll.scroll_deadzone = SCROLL_DEADZONE
	for c: Node in scroll.get_children():
		_pass_touches(c)
	if not scroll.child_entered_tree.is_connected(_pass_touches):
		scroll.child_entered_tree.connect(_pass_touches)


static func _pass_touches(n: Node) -> void:
	if n is Control and not (n is Slider or n is ScrollBar) and (n as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
		(n as Control).mouse_filter = Control.MOUSE_FILTER_PASS
	for c: Node in n.get_children():
		_pass_touches(c)
	if not n.child_entered_tree.is_connected(_pass_touches):
		n.child_entered_tree.connect(_pass_touches)


# Fills the space below the top bar (Morning, Evening, Shop, cards...). route.gd stacks the
# top bar and a body box for these screens in one column, so a screen starts where the bar
# really ends, whatever the notch, and can never cover the meters.
static func below_hud(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


# A MarginContainer with the side gutter and the safe bottom, for a screen's content.
static func margins(c: Control, top: int = 48, bottom: int = 48) -> MarginContainer:
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", GUTTER)
	m.add_theme_constant_override("margin_right", GUTTER)
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_bottom", bottom + safe(c).y)
	c.add_child(m)
	return m


static func label(text: String, variation: String = "", color: Color = Color.TRANSPARENT) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.theme_type_variation = variation
	if color.a > 0.0:
		l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func button(text: String, variation: String = "", height: int = TAP) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.theme_type_variation = variation
	b.custom_minimum_size = Vector2(TAP, height)
	return b


# "₦12,500" or "−₦300": naira with thousands commas and a real minus sign.
static func naira(v: int) -> String:
	var digits: String = str(absi(v))
	var out: String = ""
	while digits.length() > 3:
		out = "," + digits.right(3) + out
		digits = digits.left(digits.length() - 3)
	return ("−" if v < 0 else "") + "₦" + digits + out


# One shared font per weight: a new FontVariation per label meant new glyph caches and
# re-drawing the same letters every time a screen was rebuilt (heavy on old phones).
static var _fonts: Dictionary = {}


static func font(weight: int = 600) -> FontVariation:
	if not _fonts.has(weight):
		var f: FontVariation = FontVariation.new()
		f.base_font = BALOO
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_fonts[weight] = f
	return _fonts[weight] as FontVariation


static func display_font() -> Font:
	return DANFO


# A rounded flat box. edge: darker strip at the bottom (raised look); outline: Ink border.
static func box(fill: Color, radius: int = 24, edge: int = 0, outline: int = 0, pad: int = 24) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	sb.corner_detail = 6
	if outline > 0:
		sb.set_border_width_all(outline)
		sb.border_color = INK
	if edge > 0:
		sb.border_width_bottom = edge
		sb.border_color = INK if outline > 0 else fill.darkened(0.25)
	return sb


# Paper card that floats: outline and a hard offset shadow (no blur: cheap on old phones).
static func card(fill: Color = PAPER, radius: int = 40) -> StyleBoxFlat:
	var sb: StyleBoxFlat = box(fill, radius, 0, OUTLINE, 40)
	sb.shadow_color = Color(INK, 0.3)
	sb.shadow_offset = Vector2(0, 10)
	sb.shadow_size = 1
	return sb


# Gives one button the full set of states for a fill colour (normal, pressed, disabled).
static func style_button(b: Button, fill: Color, text: Color = INK, outline: int = 0) -> void:
	for state: String in ["normal", "hover", "focus"]:
		b.add_theme_stylebox_override(state, _raised(fill, outline))
	b.add_theme_stylebox_override("pressed", _pressed(fill, outline))
	b.add_theme_stylebox_override("disabled", _disabled())
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, text)


static func _raised(fill: Color, outline: int = 0) -> StyleBoxFlat:
	var sb: StyleBoxFlat = box(fill, 24, EDGE, outline, 24)
	sb.content_margin_bottom = 24 + EDGE
	return sb


# Pressed: the edge is gone and the label moves down, so the button sinks.
static func _pressed(fill: Color, outline: int = 0) -> StyleBoxFlat:
	var sb: StyleBoxFlat = box(fill.darkened(0.08), 24, 0, outline, 24)
	sb.content_margin_top = 24 + EDGE
	return sb


static func _disabled() -> StyleBoxFlat:
	var sb: StyleBoxFlat = box(SAND, 24, 0, 0, 24)
	sb.content_margin_top = 24 + EDGE / 2.0
	sb.content_margin_bottom = 24 + EDGE / 2.0
	return sb


# The project theme. Variations: Button = Primary (yellow); Secondary, Danger, Good, Choice,
# Chip, Flat. Labels: Display, Headline, Title, Body (default), Caption, OnDark.
# Panels: Card, Sheet (dark, top corners round), Bubble.
static func theme() -> Theme:
	var t: Theme = Theme.new()
	t.default_font = font(600)
	t.default_font_size = BODY
	var bold: FontVariation = font(800)

	# Buttons
	_button_type(t, "Button", YELLOW, INK, 0)
	_button_type(t, "Secondary", PAPER, INK, OUTLINE)
	_button_type(t, "Danger", BAD, PAPER, 0)
	_button_type(t, "Good", GOOD, PAPER, 0)
	_button_type(t, "Choice", PAPER, INK, OUTLINE)
	_button_type(t, "Chip", CREAM, INK, 0)
	t.set_font("font", "Button", bold)
	t.set_font_size("font_size", "Button", BUTTON)
	t.set_color("font_disabled_color", "Button", MUTED)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_constant("h_separation", "Button", 16)
	t.set_type_variation("Flat", "Button")
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		t.set_stylebox(state, "Flat", StyleBoxEmpty.new())
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(state, "Flat", MUTED)
	t.set_font_size("font_size", "Chip", LABEL)

	# Labels
	t.set_color("font_color", "Label", INK)
	t.set_constant("line_spacing", "Label", 4)
	_label_type(t, "Display", DANFO, DISPLAY, INK)
	_label_type(t, "Headline", DANFO, HEADLINE, INK)
	_label_type(t, "Title", bold, TITLE, INK)
	_label_type(t, "Caption", font(600), CAPTION, MUTED)
	_label_type(t, "OnDark", font(600), BODY, SAND)

	# Panels
	t.set_stylebox("panel", "PanelContainer", StyleBoxEmpty.new())
	t.set_type_variation("Card", "PanelContainer")
	t.set_stylebox("panel", "Card", card())
	t.set_type_variation("Sheet", "PanelContainer")
	var sheet: StyleBoxFlat = box(DARK, 48, 0, 0, 40)
	sheet.corner_radius_bottom_left = 0
	sheet.corner_radius_bottom_right = 0
	t.set_stylebox("panel", "Sheet", sheet)
	t.set_type_variation("Bubble", "PanelContainer")
	t.set_stylebox("panel", "Bubble", box(PAPER, 32, 0, OUTLINE, 24))

	# Bars, sliders, scroll
	t.set_stylebox("background", "ProgressBar", box(Color(SAND, 0.25), 12, 0, 0, 0))
	t.set_stylebox("fill", "ProgressBar", box(YELLOW, 12, 0, 0, 0))
	t.set_stylebox("slider", "HSlider", box(SAND.darkened(0.1), 20, 0, 0, 20))
	t.set_stylebox("grabber_area", "HSlider", box(YELLOW, 20, 0, 0, 20))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(YELLOW, 20, 0, 0, 20))
	var bar: StyleBoxFlat = box(Color(INK, 0.25), 6, 0, 0, 0)
	bar.content_margin_left = 6
	bar.content_margin_right = 6
	t.set_stylebox("grabber", "VScrollBar", bar)
	t.set_stylebox("grabber_highlight", "VScrollBar", bar)
	t.set_stylebox("grabber_pressed", "VScrollBar", bar)
	t.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())
	return t


static func _button_type(t: Theme, type: String, fill: Color, text: Color, outline: int) -> void:
	if type != "Button":
		t.set_type_variation(type, "Button")
	for state: String in ["normal", "hover", "focus"]:
		t.set_stylebox(state, type, _raised(fill, outline))
	t.set_stylebox("pressed", type, _pressed(fill, outline))
	t.set_stylebox("disabled", type, _disabled())
	t.set_stylebox("hover_pressed", type, _pressed(fill, outline))
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(state, type, text)


static func _label_type(t: Theme, type: String, f: Font, size: int, color: Color) -> void:
	t.set_type_variation(type, "Label")
	t.set_font("font", type, f)
	t.set_font_size("font_size", type, size)
	t.set_color("font_color", type, color)
