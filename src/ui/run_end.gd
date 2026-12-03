# Run end (screen 7): why the run ended, a score card, Play again. Covers the whole Route
# scene. Reads GameState and SaveStore (new_best, rep_earned: set before any screen hears
# run_ended); emits play_again / main_menu, the Route scene acts on them.
class_name RunEndScreen
extends Control

signal play_again
signal main_menu

const CREAM: Color = Color("#F6ECD9")
const PAPER: Color = Color("#FFFAF0")
const INK: Color = Color("#16130F")
const YELLOW: Color = Color("#F7C600")
const MUTED: Color = Ui.MUTED
# reason -> [icon, line]. Lines are in docs/COPY.md.
const REASONS: Dictionary = {
	"broke": ["cashbox", "Debt too deep. The bus is gone."],
	"no_goodwill": ["goodwill", "Nobody enters your bus."],
	"bus_dead": ["breakdown", "Bus breaks down for good."],
	"park_locked_out": ["park", "Locked out of the park."],
	"park_takeover": ["park", "The union takes over your bus."],
	"owner_took_bus": ["bus", "The owner took his bus back."],
	"week_complete": ["bus", "You survived the week!"],
}

var _box: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = CREAM
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin: MarginContainer = Ui.margins(self, 96 + Ui.safe(self).x)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 28)
	margin.add_child(_box)
	visible = false


func show_result(reason: String) -> void:
	for c: Node in _box.get_children():
		c.queue_free()
	var won: bool = reason == "week_complete"
	var entry: Array = REASONS.get(reason, ["bus", reason]) as Array
	# The badge: a gold disc for the week, a red one for a loss.
	var disc: PanelContainer = PanelContainer.new()
	disc.add_theme_stylebox_override("panel", Ui.box(YELLOW if won else Ui.BAD, 999, 0, Ui.OUTLINE + 2, 28))
	disc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var icon: IconArt = IconArt.new(str(entry[0]), 200)
	icon.tint = INK if won else PAPER
	disc.add_child(icon)
	_box.add_child(disc)
	_box.add_child(_centred(Ui.label("Week complete!" if won else "Run over", "Display")))
	var line: Label = _centred(Ui.label(str(entry[1]), "Title", Ui.GOOD if won else Ui.BAD))
	_box.add_child(line)
	if SaveStore.new_best:
		var best: PanelContainer = PanelContainer.new()
		best.add_theme_stylebox_override("panel", Ui.box(YELLOW, 16, 0, Ui.OUTLINE, 14))
		best.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var best_label: Label = Ui.label("New best!", "")
		best_label.add_theme_font_override("font", Ui.font(800))
		best_label.autowrap_mode = TextServer.AUTOWRAP_OFF  # wrapping in a shrunk panel = one letter wide
		best.add_child(best_label)
		_box.add_child(best)
	# Score card: days, cash, reputation.
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", Ui.card(PAPER, 32))
	_box.add_child(card)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 12)
	card.add_child(rows)
	var days: int = int(Data.game()["days_in_week"])
	rows.add_child(_row("Days", "%d of %d" % [GameState.day, days]))
	rows.add_child(_row("Cash", Ui.naira(GameState.cash)))
	rows.add_child(_row("Reputation", "+%d  (total %d)" % [SaveStore.rep_earned, SaveStore.reputation()]))
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(spacer)
	var again: Button = Ui.button("Play again", "", 180)
	again.add_theme_font_size_override("font_size", Ui.TITLE)
	again.pressed.connect(func() -> void:
		visible = false
		play_again.emit())
	_box.add_child(again)
	var menu: Button = Ui.button("Main menu", "Flat")
	menu.pressed.connect(func() -> void: main_menu.emit())
	_box.add_child(menu)
	visible = true
	Juice.punch(disc, 1.2)


func _row(name: String, value: String) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	var n: Label = Ui.label(name, "", MUTED)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(n)
	var v: Label = Ui.label(value, "")
	v.add_theme_font_override("font", Ui.font(800))
	v.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(v)
	return row


func _centred(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
