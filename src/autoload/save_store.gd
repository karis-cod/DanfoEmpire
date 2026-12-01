# One file: user://save.json. Empty, missing or corrupted file falls back to fresh state.
extends Node

const PATH: String = "user://save.json"
const TMP_PATH: String = "user://save.json.tmp"


func has_run() -> bool:
	return not _read().is_empty()


func save_run() -> void:
	var f: FileAccess = FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"run": GameState.to_dict()}))
	f.close()
	# Write to temp, then rename, so a killed app never leaves half a file.
	DirAccess.rename_absolute(TMP_PATH, PATH)


func load_run() -> bool:
	var data: Dictionary = _read()
	if data.is_empty():
		return false
	GameState.from_dict(data)
	return true


func _read() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var run: Variant = (parsed as Dictionary).get("run")
	return run as Dictionary if typeof(run) == TYPE_DICTIONARY else {}
