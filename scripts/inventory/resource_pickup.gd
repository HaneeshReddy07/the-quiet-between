extends Area2D

@export var item_id: StringName = &"wood"
@export var amount: int = 1

var collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if collected:
		return

	if not body is CharacterBody2D:
		return

	if InventoryManager.add_item(item_id, amount):
		collected = true			
		print("Collected ", item_id, " x", amount)
		queue_free()
