extends Node
## Local save slots with atomic replacement. Cloud sync is an adapter boundary;
## Firebase integration must be supplied by the authenticated backend layer.
signal save_written(slot: String)
signal save_loaded(slot: String, payload: Dictionary)

const SAVE_DIR := "user://saves"
const SAVE_VERSION := 1

func write_save(slot: String, payload: Dictionary) -> Error:
	if not _valid_slot(slot):
		return ERR_INVALID_PARAMETER
	var dir := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
	if dir != OK and dir != ERR_ALREADY_EXISTS:
		return dir
	var envelope := {"version": SAVE_VERSION, "saved_at_unix": int(Time.get_unix_time_from_system()), "payload": payload}
	var target := _slot_path(slot)
	var temporary := target + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(envelope))
	file.flush()
	file.close()
	var absolute_target := ProjectSettings.globalize_path(target)
	var absolute_temp := ProjectSettings.globalize_path(temporary)
	if FileAccess.file_exists(target):
		DirAccess.remove_absolute(absolute_target)
	var rename_error := DirAccess.rename_absolute(absolute_temp, absolute_target)
	if rename_error == OK:
		save_written.emit(slot)
		if has_node("/root/EventBus"):
			EventBus.save_completed.emit(slot)
	return rename_error

func read_save(slot: String) -> Dictionary:
	if not _valid_slot(slot) or not FileAccess.file_exists(_slot_path(slot)):
		return {}
	var file := FileAccess.open(_slot_path(slot), FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or int(parsed.get("version", -1)) != SAVE_VERSION:
		return {}
	var payload: Variant = parsed.get("payload", {})
	if not payload is Dictionary:
		return {}
	save_loaded.emit(slot, payload)
	return payload

func delete_save(slot: String) -> Error:
	if not _valid_slot(slot):
		return ERR_INVALID_PARAMETER
	if not FileAccess.file_exists(_slot_path(slot)):
		return ERR_FILE_NOT_FOUND
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(_slot_path(slot)))

func _valid_slot(slot: String) -> bool:
	return not slot.is_empty() and slot.length() <= 32 and slot.is_valid_identifier()

func _slot_path(slot: String) -> String:
	return SAVE_DIR.path_join(slot + ".json")
