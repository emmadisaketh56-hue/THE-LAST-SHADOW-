extends Node
## Owns the high-level application state and scene transitions.
enum GameState { BOOT, MENU, LOBBY, IN_GAME, PAUSED, CUTSCENE }

signal state_changed(previous_state: GameState, next_state: GameState)

var current_state: GameState = GameState.BOOT
var platform_name: String = "Unknown"
var is_dedicated_server: bool = false

func _ready() -> void:
	platform_name = "Android" if OS.has_feature("android") else ("Windows" if OS.has_feature("windows") else OS.get_name())
	is_dedicated_server = DisplayServer.get_name() == "headless"

func transition_to(next_state: GameState) -> bool:
	if not _is_transition_allowed(current_state, next_state):
		push_warning("Rejected game-state transition: %s -> %s" % [GameState.keys()[current_state], GameState.keys()[next_state]])
		return false
	var previous := current_state
	current_state = next_state
	state_changed.emit(previous, next_state)
	if has_node("/root/EventBus"):
		EventBus.game_state_changed.emit(previous, next_state)
	return true

func _is_transition_allowed(from_state: GameState, to_state: GameState) -> bool:
	if from_state == to_state:
		return true
	match from_state:
		GameState.BOOT: return to_state == GameState.MENU
		GameState.MENU: return to_state in [GameState.LOBBY, GameState.IN_GAME]
		GameState.LOBBY: return to_state in [GameState.MENU, GameState.IN_GAME]
		GameState.IN_GAME: return to_state in [GameState.PAUSED, GameState.CUTSCENE, GameState.MENU]
		GameState.PAUSED: return to_state in [GameState.IN_GAME, GameState.MENU]
		GameState.CUTSCENE: return to_state in [GameState.IN_GAME, GameState.MENU]
	return false

func change_scene(path: String) -> Error:
	if not ResourceLoader.exists(path):
		push_error("Scene does not exist: " + path)
		return ERR_FILE_NOT_FOUND
	return get_tree().change_scene_to_file(path)
