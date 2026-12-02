# Giving change for one passenger. No nodes, no UI.
# PLACEHOLDER by Hero for the Route scene. Karris owns the final change.gd
# and docs/RULES.md: replace or extend this, keep add_note / remove_note / reject_note.
class_name Change
extends RefCounted

var passenger: Dictionary = {}
var fare: int = 0
var due: int = 0
var given: Array[int] = []
var done: bool = true
var lost: int = 0  # naira lost on the last passenger: overpaid change or a fake note


func _init() -> void:
	EventBus.passenger_arrived.connect(_on_passenger_arrived)
	EventBus.passenger_left.connect(_on_passenger_left)


func begin(paid: int, fare_value: int) -> void:
	fare = fare_value
	due = paid - fare_value
	given = []
	done = false
	lost = 0
	EventBus.change_updated.emit(given, due)
	if due == 0 and not bool(passenger.get("exact", false)):
		_finish("exact", fare)


# An exact payer: one tap takes the fare, no change to give.
func collect() -> void:
	if not done and due == 0:
		_finish("exact", fare)


func add_note(value: int) -> void:
	if done:
		return
	given.append(value)
	_update()


# Tapping a note already given takes it back (PRD section 6).
func remove_note(value: int) -> void:
	var i: int = given.find(value)
	if done or i < 0:
		return
	given.remove_at(i)
	_update()


# Only works on a fake note: the passenger leaves, no fare, no change lost.
func reject_note() -> void:
	if done or not bool(passenger.get("fake", false)):
		return
	_finish("rejected_fake", 0)


func total() -> int:
	var t: int = 0
	for n: int in given:
		t += n
	return t


func _on_passenger_arrived(p: Dictionary) -> void:
	passenger = p
	begin(int(p["paid"]), int(p["fare"]))


func _on_passenger_left(_passenger_id: String) -> void:
	done = true


@warning_ignore("integer_division")
func _update() -> void:
	EventBus.change_updated.emit(given, due)
	var t: int = total()
	if t < due:
		return
	if bool(passenger.get("fake", false)):
		# The paid note is worthless: every naira of change is lost.
		lost = t
		_finish("accepted_fake", -t)
	elif t == due:
		_finish("exact", fare)
	else:
		lost = t - due
		lost -= lost * GameState.mod("change_loss_cut") / 100  # Cash box
		_finish("overpaid", fare - lost)


func _finish(result: String, gain: int) -> void:
	done = true
	if gain != 0:
		GameState.apply({"cash": gain})
	EventBus.passenger_served.emit(result)
