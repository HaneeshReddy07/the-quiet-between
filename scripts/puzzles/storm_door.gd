extends StaticBody2D

@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	SoundInventoryManager.sound_emitted.connect(_on_sound_emitted)


func _on_sound_emitted(sample: SoundSample) -> void:
	if sample == null:
		return

	if sample.sample_id == &"storm":
		for child in get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", true)
		$DoorVisual.hide()
		print("Storm door opened!")
