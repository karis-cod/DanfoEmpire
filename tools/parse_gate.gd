# Parse gate: loads every project script with autoloads live.
# Run as a scene (not with --check-only), because --check-only falsely fails
# any script that references an autoload. Used by scripts/smoke.sh.
extends Node


func _ready() -> void:
	var bad: int = 0
	for path: String in _scripts("res://"):
		var script: GDScript = load(path) as GDScript
		if script == null or not script.can_instantiate():
			printerr("SCRIPT ERROR: parse_gate: ", path)
			bad += 1
	print("parse_gate: checked scripts, failures: ", bad)
	get_tree().quit(1 if bad > 0 else 0)


func _scripts(dir: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		if d != "addons" and not d.begins_with("."):
			out.append_array(_scripts(dir.path_join(d)))
	return out
