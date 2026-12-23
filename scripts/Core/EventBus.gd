extends Node
## Global event hub for decoupled communication across gameplay systems.
## Emit events here; systems should connect in _ready() and disconnect when needed.

# Core / application events
signal game_state_changed(previous_state: int, next_state: int)
signal settings_changed(settings: Dictionary)
signal save_completed(slot: String)
signal save_failed(slot: String, reason: String)
signal game_saved()
signal game_loaded()

# Player events
signal player_spawned(player_node: Node)
signal player_died(player_id: String)
signal player_health_changed(current_health: float, max_health: float)
signal player_stamina_changed(current_stamina: float, max_stamina: float)
signal player_xp_gained(amount: int, total_xp: int)
signal player_level_up(new_level: int)

# Combat events
signal weapon_fired(weapon_id: String, position: Vector3, direction: Vector3)
signal damage_dealt(attacker: Node, target: Node, damage_amount: float, is_critical: bool)
signal enemy_died(enemy_id: String, position: Vector3)

# Inventory & economy events
signal item_added(item_id: String, quantity: int)
signal item_removed(item_id: String, quantity: int)
signal currency_changed(currency_type: String, new_amount: int)

# Mission & quest events
signal mission_started(mission_id: String)
signal mission_objective_updated(mission_id: String, objective_index: int, progress: float)
signal objective_updated(objective_id: String, progress: float)
signal mission_completed(mission_id: String)

# Multiplayer / network events
signal peer_connected(peer_id: int)
signal peer_disconnected(peer_id: int)
signal match_started(match_id: String)
signal match_ended(results: Dictionary)
signal nakama_connected(session_id: String)
signal network_status_changed(connected: bool)

# UI events
signal menu_opened(menu_name: String)
signal menu_closed(menu_name: String)
