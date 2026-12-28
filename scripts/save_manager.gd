class_name SaveManager
extends RefCounted

const SAVE_PATH := "user://africa_life_save.json"
const SAVE_VERSION := 1

static func save_game(data: Dictionary) -> bool:
	var payload := {
		"save_version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(true),
		"game": data
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("AFRICA LIFE: impossible d'ouvrir la sauvegarde en écriture.")
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return true

static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("AFRICA LIFE: impossible de lire la sauvegarde.")
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var payload: Dictionary = parsed
	var game: Variant = payload.get("game", {})
	if typeof(game) != TYPE_DICTIONARY:
		return {}
	return game

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

static func delete_save() -> bool:
	if FileAccess.file_exists(SAVE_PATH):
		return DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH)) == OK
	return true
