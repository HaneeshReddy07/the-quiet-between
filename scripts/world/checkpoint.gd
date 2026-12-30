extends Area2D
class_name ResonanceCheckpoint

@export var level_id: StringName = &"forgotten_city"
@export var heal_on_activate: float = 30.0

var activated: bool = false

@onready var visual: Polygon2D = $Polygon2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if visual != null:
		visual.color = Color(0.28, 0.36, 0.44, 0.85)


func _on_body_entered(body: Node2D) -> void:
	if activated or not body.is_in_group("player"):
		return

	activated = true

	if body.has_method("heal") and heal_on_activate > 0.0:
		body.call("heal", heal_on_activate)

	var current_health: Variant = body.get("current_health")
	var hp: float = float(current_health) if current_health != null else 150.0
	GameState.set_checkpoint(level_id, global_position, hp)

	if visual != null:
		visual.color = Color(0.35, 0.92, 0.82, 1.0)
		var tween := create_tween()
		tween.tween_property(visual, "scale", Vector2(1.25, 1.25), 0.15)
		tween.tween_property(visual, "scale", Vector2.ONE, 0.20)
