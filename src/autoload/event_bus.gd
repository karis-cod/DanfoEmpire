# Signals only. No logic. Contract: docs/ARCHITECTURE.md section 5.
extends Node

# run and day flow
@warning_ignore("unused_signal")
signal run_started(seed: int, is_daily: bool)
@warning_ignore("unused_signal")
signal day_started(day: int, route_id: String)
@warning_ignore("unused_signal")
signal stop_started(stop_index: int, stop_count: int)
@warning_ignore("unused_signal")
signal stop_arrived(crowd: int, seats_free: int)  # at the stop: call the fare (Passengers.call_fare)
@warning_ignore("unused_signal")
signal fuel_ran_out(cost: int)               # tank empty on the way: roadside fuel bought
@warning_ignore("unused_signal")
signal stop_cleared(stop_index: int)        # last passenger at the stop served or gone
@warning_ignore("unused_signal")
signal day_ended(ledger: Dictionary)
@warning_ignore("unused_signal")
signal run_ended(reason: String)

# meters
@warning_ignore("unused_signal")
signal cash_changed(old_value: int, new_value: int)
@warning_ignore("unused_signal")
signal meter_changed(meter: String, old_value: int, new_value: int)
@warning_ignore("unused_signal")
signal meter_in_danger(meter: String)

# passengers and change
@warning_ignore("unused_signal")
signal passenger_arrived(passenger: Dictionary)
@warning_ignore("unused_signal")
signal change_updated(given: Array[int], due: int)
@warning_ignore("unused_signal")
signal passenger_served(result: String)
@warning_ignore("unused_signal")
signal passenger_left(passenger_id: String)

# event cards
@warning_ignore("unused_signal")
signal event_card_requested()               # DayLoop: a card is due between two stops
@warning_ignore("unused_signal")
signal event_card_shown(card_id: String)
@warning_ignore("unused_signal")
signal event_choice_made(card_id: String, choice_index: int, effects: Dictionary)

# shop, unlocks, settings
@warning_ignore("unused_signal")
signal upgrade_bought(upgrade_id: String)
@warning_ignore("unused_signal")
signal unlock_bought(unlock_id: String)
@warning_ignore("unused_signal")
signal settings_changed(key: String, value: Variant)
