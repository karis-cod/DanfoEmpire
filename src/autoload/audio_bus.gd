# Sound for the whole game. Listens to EventBus and plays effects by itself, so systems
# and screens never need to know about audio. Also gives every Button a tap sound,
# a press bounce and a short vibration. Files: assets/audio/ (CC0, see CREDITS.md).
extends Node

const SOUNDS: Dictionary = {
	"tap": "res://assets/audio/tap.ogg", "swish": "res://assets/audio/swish.ogg",
	"coin": "res://assets/audio/coin.ogg", "cash": "res://assets/audio/cash.ogg",
	"error": "res://assets/audio/error.ogg", "card": "res://assets/audio/card.ogg",
	"choose": "res://assets/audio/choose.ogg", "arrive": "res://assets/audio/arrive.ogg",
	"walkoff": "res://assets/audio/walkoff.ogg", "danger": "res://assets/audio/danger.ogg",
	"day_end": "res://assets/audio/day_end.ogg", "run_end": "res://assets/audio/run_end.ogg",
	"win": "res://assets/audio/win.wav",  # own sounds: tools/make_sounds.py
	"blowout": "res://assets/audio/blowout.wav",  # own sound: tools/make_sounds.py
	"afrobeat": "res://assets/audio/card_music.ogg",  # 25 s of an afrobeat instrumental (CREDITS.md)
}
const LOOPS: Dictionary = {
	"music": "res://assets/audio/music_loop.ogg", "traffic": "res://assets/audio/traffic.ogg",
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
var _loops: Dictionary = {}  # name -> AudioStreamPlayer
var _streams: Dictionary = {}
var _music_tween: Tween
var _clip: AudioStreamPlayer  # the music-choice clip: stops on Continue (stop_clip) or at its end
var _clip_tween: Tween


func _ready() -> void:
	var cfg: Dictionary = Data.game()["audio"] as Dictionary
	for i: int in int(cfg["sfx_players"]):
		var sfx: AudioStreamPlayer = AudioStreamPlayer.new()
		sfx.volume_db = float(cfg["sfx_db"])
		add_child(sfx)
		_sfx.append(sfx)
	_clip = AudioStreamPlayer.new()
	_clip.volume_db = float(cfg["sfx_db"])
	add_child(_clip)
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
	# Sound on/off (Pause menu) is a saved setting: settings_changed("sound", on).
	muted = not bool(SaveStore.get_setting("sound", true))
	EventBus.settings_changed.connect(func(key: String, value: Variant) -> void:
		if key == "sound":
			muted = not bool(value))
	get_tree().node_added.connect(_on_node_added)
	EventBus.day_started.connect(func(_d: int, _r: String) -> void: _street(true))
	EventBus.day_ended.connect(func(_l: Dictionary) -> void:
		_street(false)
		play("day_end"))
	EventBus.run_ended.connect(func(reason: String) -> void:
		stop_clip()
		_street(false)
		play("win" if reason == "week_complete" else "run_end"))  # never the sad jingle for a win
	EventBus.passenger_arrived.connect(_on_passenger_arrived)
	EventBus.passenger_served.connect(_on_served)
	EventBus.passenger_left.connect(func(_id: String) -> void: play("walkoff"))
	EventBus.meter_in_danger.connect(func(_m: String) -> void: play("danger"))
	EventBus.event_card_shown.connect(_on_card_shown)
	EventBus.event_choice_made.connect(_on_choice_made)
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
		# Some sounds carry their own boost (game.json audio "boost_db", e.g. the blow-out).
		var cfg: Dictionary = Data.game()["audio"] as Dictionary
		p.volume_db = float(cfg["sfx_db"]) + float((cfg["boost_db"] as Dictionary).get(sound, 0))
		p.play()


# Leaving the run for the main menu (Pause > Main menu, Start over): the card song stops at
# once, the street noise stops and the music comes back. AudioBus outlives every scene, so
# the Route scene calls this as it leaves.
func leave_run() -> void:
	if _clip_tween != null:
		_clip_tween.kill()
	_clip.stop()
	_street(false)


# Street noise (traffic and crowd) only while the bus is on the road.
# On the road: street noise, and the music fades out and pauses. Off the road (menu, crew,
# Morning, Shop, Evening, run end): the music fades back in where it stopped, so a session
# does not keep hearing the start of the 60 s loop.
func _street(on: bool) -> void:
	for name: String in ["traffic", "crowd"]:
		var p: AudioStreamPlayer = _loops[name] as AudioStreamPlayer
		if on and not p.playing and _enabled:
			p.play()
		elif not on:
			p.stop()
	var music: AudioStreamPlayer = _loops["music"] as AudioStreamPlayer
	var cfg: Dictionary = Data.game()["audio"] as Dictionary
	var fade: float = float(cfg["music_fade_seconds"])
	if _music_tween != null:
		_music_tween.kill()
	_music_tween = create_tween()
	if on:
		_music_tween.tween_property(music, "volume_db", -60.0, fade)
		_music_tween.tween_callback(func() -> void: music.stream_paused = true)
	else:
		music.stream_paused = false
		_music_tween.tween_property(music, "volume_db", float(cfg["music_db"]), fade)


func _on_passenger_arrived(p: Dictionary) -> void:
	if bool(p.get("decided", false)):
		return  # re-announced after a discount choice, not a new passenger
	play("arrive")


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


# Music cards ("music" in data/events.json): when the card comes up, the song starts quietly,
# as if the radio was already on. A "louder" choice turns it up; Continue fades it out.
func _on_card_shown(card_id: String) -> void:
	play("card")
	var card: Dictionary = Data.find("events", "cards", card_id) if Data.has("events", "cards", card_id) else {}
	var stream: AudioStream = _stream(str(SOUNDS.get(str(card.get("music", "")), "")))
	if stream == null or not _enabled:
		return
	if _clip_tween != null:
		_clip_tween.kill()
	_clip.stream = stream
	_clip.volume_db = float((Data.game()["audio"] as Dictionary)["clip_low_db"])
	_clip.play()


func _on_choice_made(card_id: String, choice_index: int, effects: Dictionary) -> void:
	play("choose")
	if not Data.has("events", "cards", card_id) or not _clip.playing:
		return
	match int(effects.get("music_stop", 0)):
		2:  # the speaker blows: the song cuts dead with a pop
			if _clip_tween != null:
				_clip_tween.kill()
			_clip.stop()
			play("blowout")
			return
		1:  # turned off (calm bus, noise complaint)
			stop_clip()
			return
	var choices: Array = Data.find("events", "cards", card_id)["choices"] as Array
	if choice_index < 0 or choice_index >= choices.size() or not bool((choices[choice_index] as Dictionary).get("louder", false)):
		return  # any other choice: the music stays low until Continue
	var cfg: Dictionary = Data.game()["audio"] as Dictionary
	if _clip_tween != null:
		_clip_tween.kill()
	_clip_tween = create_tween()
	_clip_tween.tween_property(_clip, "volume_db", float(cfg["sfx_db"]), float(cfg["clip_ramp_seconds"]))


# Continue on the event card (or the run ending): the music clip fades out and stops.
func stop_clip() -> void:
	if not _clip.playing:
		return
	if _clip_tween != null:
		_clip_tween.kill()
	_clip_tween = create_tween()
	_clip_tween.tween_property(_clip, "volume_db", -60.0, float((Data.game()["audio"] as Dictionary)["clip_fade_seconds"]))
	_clip_tween.tween_callback(_clip.stop)


func _stream(path: String) -> AudioStream:
	if path == "":
		return null
	if not _streams.has(path):
		_streams[path] = load(path) if ResourceLoader.exists(path) else null
	return _streams[path] as AudioStream
