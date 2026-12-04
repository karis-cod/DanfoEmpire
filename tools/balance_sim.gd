# Balance simulator: plays whole weeks with bots through the real systems (no screens) and
# reports against the targets in docs/PRD.md section 15. Runs as a scene so autoloads are live.
#   "$GODOT" --headless --path . res://tools/balance_sim.tscn
#   "$GODOT" --headless --path . res://tools/balance_sim.tscn -- --runs=200 --bots=casual,best
# Time is simulated: each bot takes time to read a passenger and to tap a note, and patience
# runs down meanwhile, so a slow bot loses riders like a slow player does.
extends Node

const DT: float = 0.1  # simulated seconds per step
const BOTS: Dictionary = {
	# call: fare call; squeeze: pack extra riders; read/tap: seconds; slip: % chance of a wrong
	# note; spot: % chance of spotting a fake; grant: % of discounts granted; card: how a card
	# choice is picked; shop: buys upgrades; repair_at: repairs below this Bus.
	"casual": {"call": "normal", "squeeze": false, "read": 1.6, "tap": 0.9, "slip": 8, "spot": 60,
		"grant": 50, "card": "random", "shop": false, "repair_at": 25, "route": "random"},
	"greedy": {"call": "high", "squeeze": true, "read": 0.5, "tap": 0.35, "slip": 0, "spot": 100,
		"grant": 0, "card": "cash", "shop": false, "repair_at": 20, "route": "money"},
	"cautious": {"call": "cheap", "squeeze": false, "read": 0.8, "tap": 0.5, "slip": 2, "spot": 90,
		"grant": 100, "card": "safe", "shop": true, "repair_at": 60, "route": "gentle"},
	"random": {"call": "", "squeeze": false, "read": 1.0, "tap": 0.6, "slip": 10, "spot": 50,
		"grant": 50, "card": "random", "shop": true, "repair_at": -1, "route": "random"},
	"best": {"call": "smart", "squeeze": true, "read": 0.6, "tap": 0.4, "slip": 1, "spot": 95,
		"grant": 30, "card": "smart", "shop": true, "repair_at": 55, "route": "smart"},
}
const REASONS: Array[String] = ["week_complete", "broke", "owner_took_bus", "no_goodwill", "bus_dead",
	"park_locked_out", "park_takeover"]

var _loop: DayLoop
var _meters: Meters
var _pax: Passengers
var _change: Change
var _events: Events
var _shop: Shop
var _bot: Dictionary = {}
var _days_ended: int = 0
var _busy: float = 0.0
var _front: String = ""
var _first_upgrade: String = ""
var _card_picks: Dictionary = {}  # card id -> {choice index -> times}
var _src: String = "morning"       # what the bot is doing: where a Goodwill change comes from
var _gw_by_src: Dictionary = {}     # source -> [gained, lost] this bot
var _gw_days: Array[int] = []       # Goodwill at the end of each day this bot
var _cash_days: Dictionary = {}     # day -> [cash sum at day end, count]


func _ready() -> void:
	SaveStore.path = "user://balance_sim_save.json"  # never touch the real save
	SaveStore.autosave = false
	_run()
	DirAccess.remove_absolute(SaveStore.path)
	get_tree().quit()


func _run() -> void:
	var runs: int = 200
	var only: Array[String] = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--runs="):
			runs = maxi(a.trim_prefix("--runs=").to_int(), 1)
		elif a.begins_with("--bots="):
			for b: String in a.trim_prefix("--bots=").split(","):
				only.append(b)
	_loop = DayLoop.new()
	_meters = Meters.new()
	_pax = Passengers.new()
	_change = Change.new()
	_events = Events.new()
	_shop = Shop.new()
	EventBus.day_ended.connect(func(_l: Dictionary) -> void:
		_days_ended += 1
		_gw_days.append(GameState.goodwill)
		var c: Array = _cash_days.get(GameState.day, [0, 0]) as Array
		_cash_days[GameState.day] = [int(c[0]) + GameState.cash, int(c[1]) + 1])
	EventBus.meter_changed.connect(func(m: String, old: int, new: int) -> void:
		if m != "goodwill":
			return
		var g: Array = _gw_by_src.get(_src, [0, 0]) as Array
		if new > old:
			g[0] = int(g[0]) + new - old
		else:
			g[1] = int(g[1]) + old - new
		_gw_by_src[_src] = g)
	EventBus.event_choice_made.connect(_on_choice)
	print("balance sim: %d runs per bot, Classic Danfo + Sola" % runs)
	print("%-9s %6s %8s %9s %10s  %s" % ["bot", "win%", "avg day", "avg cash", "cash/day", "ended by"])
	var upgrade_stats: Dictionary = {}
	for name: String in BOTS:
		if not only.is_empty() and not name in only:
			continue
		_bot = BOTS[name] as Dictionary
		_gw_by_src = {}
		_gw_days = []
		_cash_days = {}
		var ends: Dictionary = {}
		var wins: int = 0
		var day_sum: int = 0
		var cash_sum: int = 0
		var profit_sum: int = 0
		var day_hist: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
		for i: int in runs:
			_play_run(1000 + i)
			var r: String = GameState.ended_reason
			ends[r] = int(ends.get(r, 0)) + 1
			if r == "week_complete":
				wins += 1
			day_sum += GameState.day
			day_hist[mini(GameState.day, 7)] += 1
			cash_sum += GameState.cash
			profit_sum += GameState.cash - int((Data.game()["start"] as Dictionary)["cash"])
			if bool(_bot["shop"]) and _first_upgrade != "":
				var u: Dictionary = upgrade_stats.get(_first_upgrade, {"runs": 0, "days": 0, "wins": 0}) as Dictionary
				u["runs"] = int(u["runs"]) + 1
				u["days"] = int(u["days"]) + GameState.day
				u["wins"] = int(u["wins"]) + (1 if r == "week_complete" else 0)
				upgrade_stats[_first_upgrade] = u
		var parts: Array[String] = []
		for r: String in REASONS:
			if ends.has(r):
				parts.append("%s %d%%" % [r, roundi(100.0 * int(ends[r]) / runs)])
		print("%-9s %5.1f%% %8.2f %9d %10d  %s" % [name, 100.0 * wins / runs, float(day_sum) / runs,
			cash_sum / runs, profit_sum / maxi(day_sum, 1), ", ".join(parts)])
		var hist: Array[String] = []
		for d: int in range(1, 8):
			hist.append("D%d %d%%" % [d, roundi(100.0 * day_hist[d] / runs)])
		print("          last day reached: ", ", ".join(hist))
		_report_goodwill(runs)
	_report_upgrades(upgrade_stats)
	_report_cards()


# One run: Classic Danfo and Sola (the default crew), up to the end of the week.
func _play_run(run_seed: int) -> void:
	_loop.start_run(false)
	Rng.seed_with(run_seed)  # start_run uses a fresh seed: re-roll Day 1 from this one, so runs repeat
	GameState.day = 0
	_loop.next_day()
	_events.current = {}
	_first_upgrade = ""
	for d: int in 8:
		if GameState.ended_reason != "":
			return
		_morning()
		var before: int = _days_ended
		for step: int in 20000:
			if _days_ended > before or GameState.ended_reason != "":
				break
			_step()
		if GameState.ended_reason != "":
			return
		if _days_ended == before:
			printerr("SCRIPT ERROR: balance sim soft-lock on day %d (%s)" % [GameState.day, GameState.route_id])
			GameState.ended_reason = "softlock"
			return
		_loop.next_day()


# Morning: shop (from shop_from_day), mechanic, pick a route, fill the tank.
func _morning() -> void:
	var delivery: int = int(Data.find("crew", "buses", GameState.bus_type)["delivery"])
	_src = "morning"
	if bool(_bot["shop"]) and GameState.day >= int(Data.game()["shop_from_day"]):
		_go_shopping(delivery)
	if GameState.bus < int(_bot["repair_at"]) and GameState.cash - 800 > delivery:
		_loop.repair()
	if bool(_bot["shop"]) and GameState.bus < 35 and GameState.cash > delivery + 2500:
		_shop.service()
	var route: String = _pick_route()
	var need: int = DayLoop.fuel_need(route) * (Data.find("routes", "routes", route)["stops"] as Array).size()
	var fill: int = int((Data.game()["fuel"] as Dictionary)["tank"])
	if str(_bot["route"]) == "random":
		fill = Rng.pick([0, need, fill]) as int
	elif str(_bot["route"]) == "smart":
		fill = mini(need + 5, fill)  # just enough: fuel bought in the morning is cheaper than roadside
	_loop.choose_route(route, fill)


func _go_shopping(delivery: int) -> void:
	var ids: Array[String] = []
	for u: Dictionary in Data.load_file("upgrades")["upgrades"]:
		ids.append(str(u["id"]))
	if str(_bot["card"]) == "random":
		var id: String = Rng.pick(ids) as String
		if Rng.chance(30) and GameState.cash - _shop.next_price(id) > delivery:
			_buy(id)
		return
	# Buy the cheapest upgrade that leaves the delivery plus a cushion; the sim rotates which
	# one comes first (by run) so the upgrade report compares them fairly.
	var start: int = Rng.int_range(0, ids.size() - 1)
	for k: int in ids.size():
		var id: String = ids[(start + k) % ids.size()]
		var price: int = _shop.next_price(id)
		if price > 0 and GameState.cash - price > delivery + 1500:
			_buy(id)
			return


func _buy(id: String) -> void:
	if _shop.buy(id) and _first_upgrade == "":
		_first_upgrade = id


func _pick_route() -> String:
	var options: Array[String] = GameState.routes_today
	var mode: String = str(_bot["route"])
	if mode == "random" or options.size() == 1:
		return Rng.pick(options) as String
	var best: String = options[0]
	var best_score: float = -1e9
	for id: String in options:
		var r: Dictionary = Data.find("routes", "routes", id)
		var stops: int = (r["stops"] as Array).size()
		var fare: float = (float((r["fare"] as Array)[0]) + float((r["fare"] as Array)[1])) / 2.0
		var crowd: float = (float((r["crowd"] as Array)[0]) + float((r["crowd"] as Array)[1])) / 2.0
		var money: float = fare * minf(crowd, 6.0) * stops - DayLoop.fuel_need(id) * stops * GameState.fuel_price
		var wear: float = float(int(r["wear"]) * stops)
		var score: float = money
		if mode == "gentle":
			score = -wear * 100.0 + money * 0.1
		elif mode == "smart":
			score = money - wear * (40.0 if GameState.bus > 50 else 150.0)
		if score > best_score:
			best_score = score
			best = id
	return best


# One simulated tick: a card, a fare call, or one action on the front passenger.
func _step() -> void:
	if not _events.current.is_empty():
		_src = "cards"
		_events.choose(_pick_choice())
		return
	if _pax.awaiting_call:
		_src = "fare call"
		var p: Dictionary = _pax.preview(_fare_call())
		_pax.call_fare(_fare_call(), bool(_bot["squeeze"]) and int(p["extra"]) > 0 and GameState.bus > 45)
		return
	if not _pax.current.is_empty() and not _change.done:
		var id: String = str(_pax.current["id"])
		if id != _front:
			_front = id
			_busy = float(_bot["read"])
		if _busy > 0.0:
			_busy -= DT
		else:
			_src = "passengers"
			_act()
			_busy = float(_bot["tap"])
	_src = "walk-offs"
	_pax.tick(DT)


func _fare_call() -> String:
	var call: String = str(_bot["call"])
	if call == "":
		return Rng.pick(["cheap", "normal", "high"]) as String
	if call == "smart":
		if GameState.goodwill < 35:
			return "cheap"
		return "high" if GameState.goodwill > 65 else "normal"
	if call == "cheap" and GameState.goodwill > 70:
		return "normal"
	return call


func _act() -> void:
	var p: Dictionary = _pax.current
	if bool(p.get("exact", false)):
		_change.collect()
	elif bool(p["fake"]) and Rng.chance(int(_bot["spot"])):
		_change.reject_note()
	elif int(p["discount"]) > 0 and not bool(p["decided"]):
		if Rng.chance(int(_bot["grant"])):
			_pax.grant_discount()
		else:
			_pax.refuse_discount()
	else:
		var notes: Array = Data.game()["notes"] as Array
		var left: int = _change.due - _change.total()
		if Rng.chance(int(_bot["slip"])):
			_change.add_note(int(notes[Rng.int_range(0, notes.size() - 1)]))  # a slip: maybe too much
			return
		for j: int in range(notes.size() - 1, -1, -1):
			if int(notes[j]) <= left:
				_change.add_note(int(notes[j]))
				return
		_change.add_note(int(notes[0]))  # nothing fits (should not happen: due is a multiple of 50)


# Card choice by the bot's style, among the choices it can see and afford.
func _pick_choice() -> int:
	var ok: Array[int] = []
	for i: int in _events.visible_choices():
		if _events.can_afford(i):
			ok.append(i)
	if ok.is_empty():
		printerr("SCRIPT ERROR: balance sim: card %s has no affordable choice at cash %d" % [GameState.card_id, GameState.cash])
		return 0
	var style: String = str(_bot["card"])
	if style == "random":
		return ok[Rng.int_range(0, ok.size() - 1)]
	var best: int = ok[0]
	var best_score: float = -1e9
	for i: int in ok:
		var e: Dictionary = expected(((_events.current["choices"] as Array)[i]) as Dictionary)
		var score: float = float(e["cash"]) / 100.0
		if style == "safe" or style == "smart":
			for m: String in GameState.METERS:
				var v: int = int(GameState.get(m))
				var w: float = 1.0 + (2.0 if v < 40 else 0.0)
				if m == "park" and v > 70:
					w = -2.0  # too much park standing ends the run too
				score += float(e[m]) * w
			if style == "safe":
				score -= float(e["cash"]) / 200.0  # cares less about money
			elif GameState.cash < 1500:
				score += float(e["cash"]) / 100.0  # short of the delivery: money matters more
		if score > best_score:
			best_score = score
			best = i
	return best


# Expected cash and meter change of a choice: the outcomes by weight, minus the cost.
static func expected(choice: Dictionary) -> Dictionary:
	var out: Dictionary = {"cash": 0.0, "goodwill": 0.0, "bus": 0.0, "park": 0.0}
	var total: int = 0
	for oc: Dictionary in choice["outcomes"]:
		total += int(oc.get("weight", 1))
	for oc: Dictionary in choice["outcomes"]:
		var share: float = float(int(oc.get("weight", 1))) / maxf(float(total), 1.0)
		var fx: Dictionary = oc.get("effects", {}) as Dictionary
		for k: String in out:
			out[k] = float(out[k]) + share * float(int(fx.get(k, 0)))
	out["cash"] = float(out["cash"]) - float(int(choice.get("cost", 0)))
	return out


func _on_choice(card_id: String, choice_index: int, _effects: Dictionary) -> void:
	if card_id == "":
		return
	var picks: Dictionary = _card_picks.get(card_id, {}) as Dictionary
	picks[choice_index] = int(picks.get(choice_index, 0)) + 1
	_card_picks[card_id] = picks


func _report_goodwill(runs: int) -> void:
	var high: int = 0
	var sum: int = 0
	for g: int in _gw_days:
		sum += g
		if g >= 70:
			high += 1
	var n: int = maxi(_gw_days.size(), 1)
	var parts: Array[String] = []
	for s: String in _gw_by_src:
		var g: Array = _gw_by_src[s] as Array
		parts.append("%s +%.1f/-%.1f" % [s, float(g[0]) / runs, float(g[1]) / runs])
	print("          Goodwill at day end: avg %d, 70+ on %d%% of days; per run by source: %s" % [
		sum / n, roundi(100.0 * high / n), ", ".join(parts)])
	var cash: Array[String] = []
	for d: int in range(1, 8):
		if _cash_days.has(d):
			var c: Array = _cash_days[d] as Array
			cash.append("D%d %d" % [d, int(c[0]) / maxi(int(c[1]), 1)])
	print("          cash at day end: ", ", ".join(cash))


func _report_upgrades(stats: Dictionary) -> void:
	if stats.is_empty():
		return
	print("--- first upgrade bought (shopping bots): avg last day and win rate ---")
	var total: int = 0
	for id: String in stats:
		total += int((stats[id] as Dictionary)["runs"])
	for id: String in stats:
		var u: Dictionary = stats[id] as Dictionary
		print("  %-12s %4d runs (%2d%%)  avg day %.2f  win %.1f%%" % [id, int(u["runs"]),
			roundi(100.0 * int(u["runs"]) / total), float(u["days"]) / int(u["runs"]),
			100.0 * int(u["wins"]) / int(u["runs"])])


# Cards with a choice that is at least as good on cash and every meter as all the others:
# a "correct" choice every time breaks the rule in .claude/rules/balance.md.
func _report_cards() -> void:
	var dominant: Array[String] = []
	var free: Array[String] = []
	for card: Dictionary in Data.load_file("events")["cards"]:
		var choices: Array = card["choices"] as Array
		var exps: Array[Dictionary] = []
		for c: Dictionary in choices:
			exps.append(expected(c))
			if _costs_nothing(c):
				free.append("%s: %s" % [card["id"], c["label"]])
		for i: int in exps.size():
			var beats_all: bool = exps.size() > 1
			for j: int in exps.size():
				if i != j and not _dominates(exps[i], exps[j]):
					beats_all = false
			if beats_all:
				dominant.append("%s: \"%s\"" % [card["id"], (choices[i] as Dictionary)["label"]])
	print("--- cards: %d with a choice that beats all others on every count ---" % dominant.size())
	for d: String in dominant:
		print("  ", d)
	print("--- choices where no outcome costs anything: %d ---" % free.size())
	for f: String in free:
		print("  ", f)


static func _dominates(a: Dictionary, b: Dictionary) -> bool:
	var better: bool = false
	for k: String in a:
		if float(a[k]) < float(b[k]) - 0.01:
			return false
		if float(a[k]) > float(b[k]) + 0.01:
			better = true
	return better


# Every choice costs something: a cost, or at least one outcome that loses cash or a meter.
static func _costs_nothing(c: Dictionary) -> bool:
	if int(c.get("cost", 0)) > 0 or str(c.get("needs_upgrade", "")) != "":
		return false
	for oc: Dictionary in c["outcomes"]:
		for v: Variant in (oc.get("effects", {}) as Dictionary).values():
			if int(v) < 0:
				return false
	return true
