# Mavuly Hackathon user tracking (Option 2 in the organisers' guide): one session-start when
# the game opens, then a heartbeat every few seconds while it is in front. Paused while the
# app is in the background. Android builds only, so desktop playtests, the editor and the
# smoke test never touch the network. Sends only the SDK key, a device id and the session id.
# Every failure is silent: no internet means no tracking, never a broken game.
# Settings in data/game.json "mavuly".
extends Node

const ID_PATH: String = "user://device_id"

var _session: String = ""
var _http: HTTPRequest
var _timer: Timer
var _cfg: Dictionary


func _ready() -> void:
	if not OS.has_feature("android") or OS.has_feature("demo"):
		return  # the demo APK plays itself: those sessions must not count
	process_mode = Node.PROCESS_MODE_ALWAYS  # the pause menu still counts as playing
	_cfg = Data.game()["mavuly"] as Dictionary
	_http = HTTPRequest.new()
	_http.timeout = float(_cfg["timeout_seconds"])
	_http.request_completed.connect(_on_done)
	add_child(_http)
	_timer = Timer.new()
	_timer.wait_time = float(_cfg["heartbeat_seconds"])
	_timer.timeout.connect(_tick)
	add_child(_timer)
	_timer.start()
	_tick()


func _notification(what: int) -> void:
	if _timer == null:
		return
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_timer.stop()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_timer.start()
		_tick()


# No session yet (first launch, or the last start failed offline): start one. Else heartbeat.
func _tick() -> void:
	if _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return  # last request still running
	if _session == "":
		_post("session-start", {"appKey": str(_cfg["key"]), "deviceId": _device_id()})
	else:
		_post("heartbeat", {"sessionId": _session})


func _post(endpoint: String, body: Dictionary) -> void:
	_http.request(str(_cfg["url"]) + endpoint, ["Content-Type: application/json"],
			HTTPClient.METHOD_POST, JSON.stringify(body))


func _on_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		return  # offline or timed out: try again next tick
	if code < 200 or code >= 300:
		_session = ""  # rejected or expired: start a fresh session next tick
		return
	var json: JSON = JSON.new()
	if json.parse(body.get_string_from_utf8()) == OK and typeof(json.data) == TYPE_DICTIONARY:
		_session = str((json.data as Dictionary).get("sessionId", _session))


# Android's id for this app on this phone survives restarts and reinstalls. If a phone has
# none, a random id is made once and kept in a file (Crypto, not Rng: this must not move
# the game's seeded randomness).
func _device_id() -> String:
	var id: String = OS.get_unique_id()
	if id.length() >= int(_cfg["min_device_id"]):
		return id
	if FileAccess.file_exists(ID_PATH):
		id = FileAccess.get_file_as_string(ID_PATH).strip_edges()
	if id.length() < int(_cfg["min_device_id"]):
		id = Crypto.new().generate_random_bytes(int(_cfg["random_id_bytes"])).hex_encode()
		var f: FileAccess = FileAccess.open(ID_PATH, FileAccess.WRITE)
		if f != null:
			f.store_string(id)
	return id
