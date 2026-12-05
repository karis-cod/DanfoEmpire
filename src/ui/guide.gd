# How to play: every mechanic and meter, one section per topic (data/tips.json "guide").
# Full screen; opened from the main menu and the pause menu.
# "Show tips again" makes the first-time tips appear again.
class_name GuideScreen
extends Control

const CREAM: Color = Color("#F6ECD9")
const PAPER: Color = Color("#FFFAF0")
const INK: Color = Color("#16130F")
const MUTED: Color = Ui.MUTED

var _scroll: ScrollContainer
var _again: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = CREAM
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	margin.add_theme_constant_override("margin_bottom", 48 + Ui.safe(self).y)  # gesture bar
	margin.add_theme_constant_override("margin_top", 48 + Ui.safe(self).x)  # notch
	add_child(margin)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 24)
	margin.add_child(col)
	var title: Label = _label("How to play", Ui.HEADLINE, INK)
	title.add_theme_font_override("font", Ui.display_font())
	col.add_child(title)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 20)
	_scroll.add_child(box)
	Ui.touch_scroll(_scroll)
	for page: Dictionary in Data.load_file("tips")["guide"]:
		var panel: PanelContainer = PanelContainer.new()
		var sb: StyleBoxFlat = Ui.card(PAPER, 24)
		sb.set_content_margin_all(32)
		panel.add_theme_stylebox_override("panel", sb)
		box.add_child(panel)
		var inner: VBoxContainer = VBoxContainer.new()
		inner.add_theme_constant_override("separation", 12)
		panel.add_child(inner)
		inner.add_child(_label(str(page["title"]), 52, INK))
		var grid: GridContainer = GridContainer.new()  # "icon:value|icon:value"
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 48)
		grid.add_theme_constant_override("v_separation", 16)
		inner.add_child(grid)
		for item: String in Tips.fill(str(page["text"])).split("|"):
			grid.add_child(IconArt.chip(item.get_slice(":", 0), item.get_slice(":", 1)))
	_again = Button.new()
	_again.theme_type_variation = "Flat"
	_again.custom_minimum_size = Vector2(0, 126)
	_again.add_theme_font_size_override("font_size", 40)
	_again.pressed.connect(func() -> void:
		SaveStore.reset_tips()
		_again.text = "Tips will show again")
	box.add_child(_again)
	var back: Button = Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(0, 170)
	back.add_theme_font_size_override("font_size", 56)
	back.pressed.connect(func() -> void: visible = false)
	col.add_child(back)
	visible = false


func open() -> void:
	_again.text = "Show first-time tips again"
	_scroll.scroll_vertical = 0
	visible = true


func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
