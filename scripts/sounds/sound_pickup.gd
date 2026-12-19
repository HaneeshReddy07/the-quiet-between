extends Area2D

@export var sound_sample: SoundSample

var collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)



func _on_body_entered(body: Node2D) -> void:
	if collected:
		return

	if not body is CharacterBody2D:
		return

	if sound_sample == null:
		push_warning("No sound sample assigned!")
		return

	if SoundInventoryManager.collect_sound(sound_sample):
		collected = true
		print("Collected sound: ", sound_sample.display_name)
		queue_free()

	elif SoundInventoryManager.has_sound(sound_sample.sample_id):
		collected = true
		print("Sound already collected: ", sound_sample.display_name)
		queue_free()
