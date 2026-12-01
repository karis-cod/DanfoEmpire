# Plays short sounds by name: tap, coin, error, horn, card, day_end.
# Stub until Karris adds licensed files to assets/audio/ (log them in CREDITS.md).
extends Node

const SOUNDS: Dictionary = {}

var _player: AudioStreamPlayer


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	add_child(_player)


func play(sound: String) -> void:
	var stream: AudioStream = SOUNDS.get(sound) as AudioStream
	if stream == null:
		return
	_player.stream = stream
	_player.play()
