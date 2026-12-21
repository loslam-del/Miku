extends Node
class_name SaveSystem

const SAVE_PATH := "user://city_signals_save.json"
const BACKUP_PATH := "user://city_signals_save.backup.json"
const SAVE_VERSION := 1

var loaded_mission_state: String = "not_started"

func save_game(player: PlayerController, events: EventDirector, world: WorldBuilder, mission_state: String) -> bool:
	var payload := {
		"version": SAVE_VERSION,
		"player_position": [player.global_position.x, player.global_position.y, player.global_position.z],
		"door_inside": world.door_inside,
		"mission_state": mission_state,
		"events": events.get_save_data()
	}
	var json_text := JSON.stringify(payload, "\t")
	if FileAccess.file_exists(SAVE_PATH):
		var old_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if old_file != null:
			var old_text := old_file.get_as_text()
			var old_check := JSON.new()
			if old_check.parse(old_text) == OK and old_check.data is Dictionary:
				var backup := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
				if backup != null:
					backup.store_string(old_text)
					backup.close()
	var file := FileAccess.open(SAVE_PATH + ".tmp", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(json_text)
	file.flush()
	file.close()
	var dir := DirAccess.open("user://")
	if dir == null:
		return false
	if dir.file_exists("city_signals_save.json"):
		dir.remove("city_signals_save.json")
	var rename_error := dir.rename("city_signals_save.json.tmp", "city_signals_save.json")
	return rename_error == OK

func load_game(player: PlayerController, events: EventDirector, world: WorldBuilder) -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parser := JSON.new()
	var error := parser.parse(file.get_as_text())
	file.close()
	if error != OK or not parser.data is Dictionary:
		return false
	var data: Dictionary = parser.data
	if int(data.get("version", -1)) != SAVE_VERSION:
		return false
	var position_data: Array = data.get("player_position", [])
	if position_data.size() == 3:
		player.global_position = Vector3(float(position_data[0]), float(position_data[1]), float(position_data[2]))
	world.door_inside = bool(data.get("door_inside", false))
	loaded_mission_state = str(data.get("mission_state", "not_started"))
	events.load_save_data(data.get("events", {}))
	return true
