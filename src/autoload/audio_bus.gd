# Sound for the whole game. Listens to EventBus and plays effects by itself, so systems
# and screens never need to know about audio. Also gives every Button a tap sound,
# a press bounce and a short vibration. Files: assets/audio/ (CC0, see CREDITS.md).
# Passenger voices: assets/voices/<type>_<line index>.ogg, played when the file exists.
extends Node

const SOUNDS: Dictionary = {
	"tap": "res://assets/audio/tap.ogg", "swish": "res://assets/audio/swish.ogg",
	"coin": "res://assets/audio/coin.ogg", "cash": "res://assets/audio/cash.ogg",
	"error": "res://assets/audio/error.ogg", "card": "res://assets/audio/card.ogg",
	"choose": "res://assets/audio/choose.ogg", "arrive": "res://assets/audio/arrive.ogg",
	"walkoff": "res://assets/audio/walkoff.ogg", "danger": "res://assets/audio/danger.ogg",
	"day_end": "res://assets/audio/day_end.ogg", "run_end": "res://assets/audio/run_end.ogg",
}
const LOOPS: Dictionary = {
	"music": "res://assets/audio/music.ogg", "traffic": "res://assets/audio/traffic.ogg",
	"crowd": "res://assets/audio/crowd.ogg",
}

var muted: bool = false:
	set(value):
		muted = value
		AudioServer.set_bus_mute(0, value)

# Silent in headless runs (tests, tools): they quit in the same frame a sound starts,
# and the engine then reports the playbacks as leaked.
var _enabled: bool = DisplayServer.get_name() != "headless"
var _sfx: Array[AudioStreamPlayer] = []  # round-robin, so sounds overlap instead of cutting off
var _next: int = 0
var _voice: AudioStreamPlayer
var _loops: Dictionary = {}  # name -> AudioStreamPlayer
var _streams: Dictionary = {}


func _ready() -> void:
	var cfg: Dictionary = Data.game()["audio"] as Dictionary
	for i: int in int(cfg["sfx_players"]):
		var sfx: AudioStreamPlayer = AudioStreamPlayer.new()
		sfx.volume_db = float(cfg["sfx_db"])
		add_child(sfx)
		_sfx.append(sfx)
	_voice = AudioStreamPlayer.new()
	_voice.volume_db = float(cfg["voice_db"])
	add_child(_voice)
	for name: String in LOOPS:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		var stream: AudioStreamOggVorbis = load(str(LOOPS[name])) as AudioStreamOggVorbis
		if stream != null:
			stream.loop = true
		p.stream = stream
		p.volume_db = float(cfg[name + "_db"])
		add_child(p)
		_loops[name] = p
	if _enabled:
		(_loops["music"] as AudioStreamPlayer).play()
	get_tree().node_added.connect(_on_node_added)
	EventBus.day_started.connect(func(_d: int, _r: String) -> void: _street(true))
	EventBus.day_ended.connect(func(_l: Dictionary) -> void:
		_street(false)
		play("day_end"))
	EventBus.run_ended.connect(func(_r: String) -> void:
		_street(false)
		play("run_end"))
	EventBus.passenger_arrived.connect(_on_passenger_arrived)
	EventBus.passenger_served.connect(_on_served)
	EventBus.passenger_left.connect(func(_id: String) -> void: play("walkoff"))
	EventBus.meter_in_danger.connect(func(_m: String) -> void: play("danger"))
	EventBus.event_card_shown.connect(func(_id: String) -> void: play("card"))
	EventBus.event_choice_made.connect(func(_id: String, _i: int, _e: Dictionary) -> void: play("choose"))
	EventBus.upgrade_bought.connect(func(_id: String) -> void: play("cash"))


# A stream still playing at quit is reported as leaked (and fails the smoke test).
func _exit_tree() -> void:
	for c: Node in get_children():
		(c as AudioStreamPlayer).stop()
		(c as AudioStreamPlayer).stream = null


func play(sound: String) -> void:
	var stream: AudioStream = _stream(str(SOUNDS.get(sound, "")))
	if stream != null and _enabled:
		var p: AudioStreamPlayer = _sfx[_next]
		_next = (_next + 1) % _sfx.size()
		p.stream = stream
		p.play()


# Street noise (traffic and crowd) only while the bus is on the road.
func _street(on: bool) -> void:
	for name: String in ["traffic", "crowd"]:
		var p: AudioStreamPlayer = _loops[name] as AudioStreamPlayer
		if on and not p.playing and _enabled:
			p.play()
		elif not on:
			p.stop()


func _on_passenger_arrived(p: Dictionary) -> void:
	if bool(p.get("decided", false)):
		return  # re-announced after a discount choice, not a new passenger
	play("arrive")
	var voice: AudioStream = _stream("res://assets/voices/%s_%d.ogg" % [p.get("type", ""), int(p.get("line_index", 0))])
	if voice != null and _enabled:
		_voice.stream = voice
		_voice.play()


func _on_served(result: String) -> void:
	match result:
		"exact":
			play("coin")
			play("cash")
		"overpaid", "accepted_fake":
			play("error")
		"rejected_fake":
			play("swish")


# Every button: bounce, tap sound (or its own "sound" meta, e.g. swish for notes), buzz.
func _on_node_added(node: Node) -> void:
	var b: BaseButton = node as BaseButton
	if b == null:
		return
	b.button_down.connect(func() -> void:
		play(str(b.get_meta("sound", "tap")))
		Input.vibrate_handheld(int((Data.game()["audio"] as Dictionary)["vibrate_ms"]))
		b.pivot_offset = b.size / 2
		var t: Tween = b.create_tween()
		t.tween_property(b, "scale", Vector2(0.93, 0.93), 0.05)
		t.tween_property(b, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))


func _stream(path: String) -> AudioStream:
	if path == "":
		return null
	if not _streams.has(path):
		_streams[path] = load(path) if ResourceLoader.exists(path) else null
	return _streams[path] as AudioStream
