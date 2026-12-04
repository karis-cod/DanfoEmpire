# One file: user://save.json = {"run": {...}, "meta": {...}}.
# Saves the run by itself at the start of each stop, when a card shows, at the end of each
# day and after each purchase; deletes the run when it ends. "meta" outlives runs: the
# best day reached and the settings. Empty, missing or corrupted file = fresh state.
extends Node

const RENAME_TRIES: int = 5      # see _write
const RENAME_WAIT_MS: int = 20

var path: String = "user://save.json":  # tests point this elsewhere
	set(value):
		path = value
		_meta = _section("meta")
var _meta: Dictionary = {}
var _loaded: bool = false  # Continue was pressed: the Route scene resumes instead of starting
var new_best: bool = false  # the run that just ended beat the best day (for the run end screen)
var rep_earned: int = 0     # reputation the run that just ended earned (for the run end screen)
var _daily: bool = false    # Daily route was pressed: the Route scene starts today's daily run
var autosave: bool = true   # the balance sim and edge-case runner turn this off (thousands of runs)


func _ready() -> void:
	_meta = _section("meta")
	EventBus.run_started.connect(func(_seed: int, _daily: bool) -> void: save_run())
	EventBus.stop_started.connect(func(_i: int, _n: int) -> void: save_run())
	EventBus.event_card_shown.connect(func(_id: String) -> void: save_run())
	EventBus.day_ended.connect(func(_ledger: Dictionary) -> void: save_run())
	EventBus.upgrade_bought.connect(func(_id: String) -> void: save_run())
	EventBus.run_ended.connect(_on_run_ended)
	EventBus.settings_changed.connect(_on_settings_changed)


func has_run() -> bool:
	return not _section("run").is_empty()


func save_run() -> void:
	if GameState.ended_reason != "" or not autosave:
		return
	var run: Dictionary = GameState.to_dict()
	run["rng"] = str(Rng.state)  # a string: JSON numbers lose the low bits of a 64-bit int
	_write(run)


func load_run() -> bool:
	var run: Dictionary = _section("run")
	if run.is_empty():
		return false
	GameState.from_dict(run)
	var rng: String = str(run.get("rng", ""))
	if rng.is_valid_int():
		Rng.state = rng.to_int()
	_loaded = true
	return true


# The Route scene asks once: true means resume the loaded run.
func take_loaded() -> bool:
	var loaded: bool = _loaded
	_loaded = false
	return loaded


# Daily route (main menu): ask the Route scene for today's daily run.
func request_daily() -> void:
	_daily = true


# True once after request_daily, so the Route scene starts the daily run.
func take_daily() -> bool:
	var daily: bool = _daily
	_daily = false
	return daily


# Today's best daily result, {"day": int, "cash": int}, or {} if not played today.
func daily_best() -> Dictionary:
	var d: Variant = _meta.get("daily")
	if typeof(d) != TYPE_DICTIONARY or str((d as Dictionary).get("date", "")) != Rng.today():
		return {}
	return {"day": int((d as Dictionary).get("day", 0)), "cash": int((d as Dictionary).get("cash", 0))}


# Quit run (Pause menu): the run is gone, meta stays.
func clear_run() -> void:
	_write({})


func best_day() -> int:
	var best: Variant = _meta.get("best_day", 0)
	return int(best) if typeof(best) in [TYPE_INT, TYPE_FLOAT] else 0


func get_setting(key: String, fallback: Variant) -> Variant:
	var settings: Variant = _meta.get("settings")
	if typeof(settings) != TYPE_DICTIONARY:
		return fallback
	return (settings as Dictionary).get(key, fallback)


# Reputation: earned at the end of each run, spent on the "Your crew" screen to unlock
# buses and drivers (data/crew.json "unlock").
func reputation() -> int:
	var rep: Variant = _meta.get("reputation", 0)
	return int(rep) if typeof(rep) in [TYPE_INT, TYPE_FLOAT] else 0


func is_unlocked(id: String, cost: int) -> bool:
	var unlocked: Variant = _meta.get("unlocked", [])
	return cost <= 0 or (typeof(unlocked) == TYPE_ARRAY and id in (unlocked as Array))


func unlock(id: String, cost: int) -> bool:
	if is_unlocked(id, cost) or reputation() < cost:
		return false
	var unlocked: Array = (_meta.get("unlocked") as Array) if typeof(_meta.get("unlocked")) == TYPE_ARRAY else []
	unlocked.append(id)
	_meta["unlocked"] = unlocked
	_meta["reputation"] = reputation() - cost
	_write(_section("run"))
	return true


# First-time tips (data/tips.json): seen ones are kept in meta and never shown again.
func tip_seen(id: String) -> bool:
	var seen: Variant = _meta.get("tips_seen", [])
	return typeof(seen) == TYPE_ARRAY and id in (seen as Array)


func mark_tip(id: String) -> void:
	if tip_seen(id):
		return
	var seen: Array = (_meta.get("tips_seen") as Array) if typeof(_meta.get("tips_seen")) == TYPE_ARRAY else []
	seen.append(id)
	_meta["tips_seen"] = seen
	_write(_section("run"))


func reset_tips() -> void:
	_meta["tips_seen"] = []
	_write(_section("run"))


# Connected before any scene, so new_best, rep_earned and best_day() are ready when a
# screen hears run_ended.
func _on_run_ended(reason: String) -> void:
	if not autosave:
		return
	new_best = GameState.day > best_day()
	_meta["best_day"] = maxi(best_day(), GameState.day)
	var rep: Dictionary = Data.game()["reputation"] as Dictionary
	rep_earned = GameState.day * int(rep["per_day"]) + (int(rep["week_bonus"]) if reason == "week_complete" else 0)
	_meta["reputation"] = reputation() + rep_earned
	if GameState.is_daily:  # replays allowed: keep the day's best (more days, then more cash)
		var best: Dictionary = daily_best()
		if best.is_empty() or GameState.day > int(best["day"]) \
				or (GameState.day == int(best["day"]) and GameState.cash > int(best["cash"])):
			_meta["daily"] = {"date": Rng.today(), "day": GameState.day, "cash": GameState.cash}
	clear_run()


func _on_settings_changed(key: String, value: Variant) -> void:
	var settings: Variant = _meta.get("settings")
	if typeof(settings) != TYPE_DICTIONARY:
		settings = {}
	(settings as Dictionary)[key] = value
	_meta["settings"] = settings
	_write(_section("run"))


func _write(run: Dictionary) -> void:
	var data: Dictionary = {"meta": _meta}
	if not run.is_empty():
		data["run"] = run
	var tmp: String = path + ".tmp"
	var text: String = JSON.stringify(data)
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(text)
	f.close()
	# Write to temp, then rename, so a killed app never leaves half a file. Windows can refuse
	# the rename for a moment (a virus scanner holding the new file): try again, and if it
	# still refuses, write the file directly: a save that is not atomic beats a lost save.
	for i: int in RENAME_TRIES:
		if DirAccess.rename_absolute(tmp, path) == OK:
			return
		OS.delay_msec(RENAME_WAIT_MS)
	var direct: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if direct == null:
		push_warning("save: could not write %s" % path)
		return
	direct.store_string(text)
	direct.close()
	DirAccess.remove_absolute(tmp)


func _section(key: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json: JSON = JSON.new()  # not JSON.parse_string: that logs an ERROR on a broken file
	if json.parse(FileAccess.get_file_as_string(path)) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	var part: Variant = (json.data as Dictionary).get(key)
	return part as Dictionary if typeof(part) == TYPE_DICTIONARY else {}
