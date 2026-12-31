extends Node

const SAVE_PATH: String = "user://murmurwake_save.json"


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(player_hp: float = -1.0) -> bool:
	var hp: float = player_hp if player_hp > 0.0 else GameState.saved_player_health

	var sound_ids: Array[String] = []
	for sample in SoundInventoryManager.get_collected_sounds():
		if sample != null:
			sound_ids.append(String(sample.sample_id))

	var completed: Array[String] = []
	for lvl in GameState.completed_levels:
		completed.append(String(lvl))

	var data: Dictionary = {
		"current_level_id": String(GameState.current_level_id),
		"completed_levels": completed,
		"has_checkpoint": GameState.has_checkpoint,
		"checkpoint_level_id": String(GameState.checkpoint_level_id),
		"checkpoint_x": GameState.checkpoint_position.x,
		"checkpoint_y": GameState.checkpoint_position.y,
		"player_health": hp,
		"inventory": InventoryManager.get_inventory(),
		"sounds": sound_ids,
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write save file!")
		return false

	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	print("Game saved to ", SAVE_PATH)
	return true


func load_game() -> bool:
	if not has_save():
		print("No save file found.")
		return false

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false

	var parsed = JSON.parse_string(file.get_as_text())
	file.close()

	if not (parsed is Dictionary):
		push_warning("Save file is corrupted.")
		return false

	var data: Dictionary = parsed

	GameState.current_level_id = StringName(str(data.get("current_level_id", "forgotten_city")))
	GameState.completed_levels.clear()
	var saved_completed = data.get("completed_levels", [])
	if saved_completed is Array:
		for lvl in saved_completed:
			GameState.completed_levels[StringName(str(lvl))] = true
	elif saved_completed is Dictionary:
		for key in saved_completed.keys():
			GameState.completed_levels[StringName(str(key))] = true

	GameState.has_checkpoint = bool(data.get("has_checkpoint", false))
	GameState.checkpoint_level_id = StringName(str(data.get("checkpoint_level_id", "")))
	GameState.checkpoint_position = Vector2(
		float(data.get("checkpoint_x", 0.0)),
		float(data.get("checkpoint_y", 0.0))
	)
	GameState.saved_player_health = float(data.get("player_health", 150.0))

	InventoryManager.items.clear()
	var saved_inv = data.get("inventory", {})
	if saved_inv is Dictionary:
		for key in saved_inv.keys():
			InventoryManager.add_item(StringName(str(key)), int(saved_inv[key]))

	var sound_paths: Dictionary = {
		"rain": "res://resources/sounds/rain.tres",
		"wind": "res://resources/sounds/wind.tres",
		"storm": "res://resources/sounds/storm.tres",
	}
	SoundInventoryManager.collected_sounds.clear()
	for sid in data.get("sounds", []):
		var path: String = str(sound_paths.get(str(sid), ""))
		if path != "" and ResourceLoader.exists(path):
			var sample = load(path)
			if sample is SoundSample:
				SoundInventoryManager.collect_sound(sample)

	return GameState.go_to_level(GameState.current_level_id, GameState.saved_player_health)


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)
