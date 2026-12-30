extends Area2D
class_name LevelExit

@export var current_level_id: StringName = &"forgotten_city"
@export var target_level_id: StringName = &"sunken_station"
@export var required_sound: StringName = &""

var unlocked: bool = false
var transitioning: bool = false

@onready var visual: Polygon2D = $Polygon2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	unlocked = required_sound == &""
	_update_visual()

	if not unlocked:
		SoundInventoryManager.sound_emitted.connect(_on_sound_emitted)


func _on_sound_emitted(sample: SoundSample) -> void:
	if unlocked or sample == null:
		return
	if sample.sample_id == required_sound:
		unlocked = true
		_update_visual()
		print("Level exit unlocked by sound: ", sample.display_name)


func _update_visual() -> void:
	if visual == null:
		return
	if unlocked:
		visual.color = Color(0.32, 0.85, 0.95, 0.95)
	else:
		visual.color = Color(0.38, 0.24, 0.28, 0.85)


func _on_body_entered(body: Node2D) -> void:
	if transitioning or not body.is_in_group("player"):
		return

	if not unlocked:
		print("Exit sealed — emit ", required_sound, " to open the path to ", target_level_id)
		return

	transitioning = true
	GameState.mark_level_completed(current_level_id)
	var current_health: Variant = body.get("current_health")
	var hp: float = float(current_health) if current_health != null else 150.0
	if not GameState.go_to_level(target_level_id, hp):
		transitioning = false
