extends StaticBody2D

@onready var mechanism_visual: ColorRect = $MechanismVisual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	SoundInventoryManager.sound_emitted.connect(_on_sound_emitted)


	mechanism_visual.position = Vector2(-40, -40)
	mechanism_visual.size = Vector2(80, 80)

func _on_sound_emitted(sample: SoundSample) -> void:
	if sample == null:
		return

	if sample.sample_id == &"wind":
		collision_shape.set_deferred("disabled", true)
		mechanism_visual.hide()
		print("Wind mechanism activated!")
