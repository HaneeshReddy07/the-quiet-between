extends Area2D

@export var item_id: StringName = &"wood"
@export var amount: int = 1

var collected: bool = false
var bob_time: float = 0.0

const RESOURCE_COLORS: Dictionary = {
	&"wood": Color(0.68, 0.45, 0.25, 1.0),
	&"stone": Color(0.62, 0.68, 0.74, 1.0),
	&"herbs": Color(0.32, 0.82, 0.58, 1.0),
	&"scrap": Color(0.74, 0.58, 0.42, 1.0),
}

@onready var visual: Polygon2D = $Polygon2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	bob_time = randf_range(0.0, TAU)
	_apply_visual()


func _apply_visual() -> void:
	if visual == null:
		return
	visual.color = RESOURCE_COLORS.get(item_id, Color(0.85, 0.85, 0.85, 1.0))
	visual.scale = Vector2(0.16, 0.22)


func _process(delta: float) -> void:
	if collected or visual == null:
		return
	bob_time += delta * 3.0
	visual.position.y = sin(bob_time) * 3.0


func _on_body_entered(body: Node2D) -> void:
	if collected:
		return

	if not body.is_in_group("player"):
		return

	if InventoryManager.add_item(item_id, amount):
		collected = true
		set_deferred("monitoring", false)
		if collision_shape != null:
			collision_shape.set_deferred("disabled", true)
		print("Collected ", item_id, " x", amount)
		queue_free()
