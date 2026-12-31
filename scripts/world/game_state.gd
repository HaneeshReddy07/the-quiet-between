extends Node

signal checkpoint_set(level_id: StringName, position: Vector2, health: float)
signal level_changed(level_id: StringName)
signal checkpoint_activated(level_id: StringName, position: Vector2)

const LEVEL_SCENE_PATHS: Dictionary = {
	&"forgotten_city": "res://scenes/levels/forgotten_city.tscn",
	&"sunken_station": "res://scenes/levels/sunken_station.tscn",
	&"silent_factory": "res://scenes/levels/silent_factory.tscn",
	&"lost_laboratory": "res://scenes/levels/lost_laboratory.tscn",
	&"last_signal": "res://scenes/levels/last_signal.tscn",
}

var current_level_id: StringName = &"forgotten_city"
var completed_levels: Dictionary = {}
var checkpoint_data: Dictionary = {}
var pending_respawn_position: Vector2 = Vector2.ZERO
var pending_respawn_health: float = 150.0
var has_pending_respawn: bool = false
var has_checkpoint: bool = false
var checkpoint_level_id: StringName = &""
var checkpoint_position: Vector2 = Vector2.ZERO
var saved_player_health: float = 150.0


func set_checkpoint(level_id: StringName, position: Vector2, health: float) -> void:
	checkpoint_data[level_id] = {
		"position": position,
		"health": health,
	}
	has_checkpoint = true
	checkpoint_level_id = level_id
	checkpoint_position = position
	saved_player_health = health
	checkpoint_set.emit(level_id, position, health)
	checkpoint_activated.emit(level_id, position)


func get_checkpoint(level_id: StringName) -> Dictionary:
	var checkpoint: Dictionary = checkpoint_data.get(level_id, {})
	return checkpoint.duplicate(true)


func mark_level_completed(level_id: StringName) -> void:
	completed_levels[level_id] = true


func is_level_completed(level_id: StringName) -> bool:
	return completed_levels.get(level_id, false)


func go_to_level(target_level_id: StringName, health: float) -> bool:
	var scene_path: String = LEVEL_SCENE_PATHS.get(target_level_id, "")
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		push_error("GameState: level scene does not exist for %s" % target_level_id)
		return false

	var checkpoint: Dictionary = get_checkpoint(target_level_id)
	has_pending_respawn = not checkpoint.is_empty()
	pending_respawn_position = checkpoint.get("position", Vector2.ZERO)
	pending_respawn_health = health
	saved_player_health = health

	var error: Error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("GameState: failed to load level %s (error %s)" % [target_level_id, error])
		return false

	current_level_id = target_level_id
	level_changed.emit(target_level_id)
	return true


func get_level_display_name(level_id: StringName) -> String:
	match level_id:
		&"forgotten_city":
			return "Forgotten City"
		&"sunken_station":
			return "Sunken Station"
		&"silent_factory":
			return "Silent Factory"
		&"lost_laboratory":
			return "Lost Laboratory"
		&"last_signal":
			return "Last Signal"
	return String(level_id).capitalize()



