# Reads data/*.json once and caches it. A missing or broken file logs an ERROR
# (the smoke test fails on it) and returns an empty Dictionary.
class_name Data
extends RefCounted

static var _cache: Dictionary = {}


static func load_file(file: String) -> Dictionary:
	if not _cache.has(file):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file))
		if typeof(parsed) != TYPE_DICTIONARY:
			push_error("data: cannot read data/%s.json" % file)
			parsed = {}
		_cache[file] = parsed
	return _cache[file] as Dictionary


# Entry with this id in the list under list_key, for example find("routes", "routes", "yaba").
static func find(file: String, list_key: String, id: String) -> Dictionary:
	for entry: Dictionary in load_file(file).get(list_key, []):
		if str(entry.get("id", "")) == id:
			return entry
	push_error("data: no %s with id %s in data/%s.json" % [list_key, id, file])
	return {}


# Like find, but quiet: for checking ids that may come from a damaged save.
static func has(file: String, list_key: String, id: String) -> bool:
	for entry: Dictionary in load_file(file).get(list_key, []):
		if str(entry.get("id", "")) == id:
			return true
	return false


static func game() -> Dictionary:
	return load_file("game")
