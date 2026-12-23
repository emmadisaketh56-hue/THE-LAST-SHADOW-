extends Node
## Global, typed event hub. Keep gameplay systems decoupled.
signal game_state_changed(previous_state: int, next_state: int)
signal settings_changed(settings: Dictionary)
signal save_completed(slot: String)
signal save_failed(slot: String, reason: String)
signal player_died(player_id: String)
signal objective_updated(objective_id: String, progress: float)
signal network_status_changed(connected: bool)
