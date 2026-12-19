extends StaticBody2D


@onready var mechanism_visual: ColorRect = $ColorRect
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	SoundInventoryManager.sound_emitted.connect(_on_sound_emitted)


func _on_sound_emitted(sample: SoundSample) -> void:
	if sample == null:
		return
	if sample.sample_id == &"rain":
		collision_shape.set_deferred("disabled", true)
		mechanism_visual.hide()
		print("Rain resource activated")
