# First-time tips: a short bubble the first time each thing happens (data/tips.json).
# SaveStore remembers which were seen. While one is open the Route scene waits.
# Sits on top of every screen; tips that arrive together queue up.
class_name Tips
extends Control

const INK: Color = Color("#16130F")
const PAPER: Color = Color("#FFFAF0")
const MUTED: Color = Color("#7A6A58")
const YELLOW: Color = Color("#F7C600")

var enabled: bool = true
var _queue: Array[String] = []
var _title: Label
var _text: Label
var _panel: PanelContainer


# Fills {days}, {debt_limit}, {strikes}, {danger}, {shop_day}, {roadside} from game.json.
static func fill(text: String) -> String:
	var g: Dictionary = Data.game()
	return text.format({"days": int(g["days_in_week"]), "debt_limit": int(g["debt_limit"]),
		"strikes": int(g["owner_strikes"]), "danger": int(g["danger_at"]), "shop_day": int(g["shop_from_day"]),
		"roadside": int((g["fuel"] as Dictionary)["roadside_mult"])})  # JSON numbers are floats: "7.0"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(INK, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_panel = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.set_corner_radius_all(40)
	sb.set_content_margin_all(48)
	sb.set_border_width_all(6)
	sb.border_color = YELLOW
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.anchor_left = 0.05
	_panel.anchor_right = 0.95
	_panel.anchor_top = 0.17  # upper half: the buttons it talks about stay visible below
	add_child(_panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 24)
	_panel.add_child(box)
	_title = _label(64, INK)
	box.add_child(_title)
	_text = _label(44, MUTED)
	box.add_child(_text)
	var ok: Button = Button.new()
	ok.text = "Got it"
	ok.custom_minimum_size = Vector2(0, 140)
	ok.add_theme_font_size_override("font_size", 52)
	ok.pressed.connect(_next)
	box.add_child(ok)
	visible = false


# Shows the tip once ever; does nothing if it was seen, is queued, or tips are off.
func show_tip(id: String) -> void:
	if not enabled or SaveStore.tip_seen(id) or id in _queue:
		return
	_queue.append(id)
	if not visible:
		_open(id)


func _open(id: String) -> void:
	var tip: Dictionary = Data.find("tips", "tips", id)
	_title.text = str(tip["title"])
	_text.text = Tips.fill(str(tip["text"]))
	_panel.offset_bottom = 0
	visible = true
	Juice.punch(_panel, 1.05)


func _next() -> void:
	SaveStore.mark_tip(_queue.pop_front())
	if _queue.is_empty():
		visible = false
	else:
		_open(_queue[0])


func _label(size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
