extends CharacterBody2D

signal health_changed(current_health: float, max_health: float)

var max_health: float = 100.0
var current_health: float = 100.0


@export var speed: float = 150.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var last_direction: Vector2 = Vector2.DOWN

func _physics_process(_delta: float) -> void:
	var input_vector: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)

	velocity = input_vector * speed
	move_and_slide()

	if input_vector != Vector2.ZERO:
		last_direction = input_vector
		play_animation("walk_" + get_direction(input_vector))
	else:
		play_animation("idle_" + get_direction(last_direction))


func get_direction(input_vector: Vector2) -> String:
	if abs(input_vector.x) > abs(input_vector.y):
		return "right" if input_vector.x > 0 else "left"
	else:
		return "down" if input_vector.y > 0 else "up"


func play_animation(animation_name: String) -> void:
	if anim.animation != animation_name:
		anim.play(animation_name)

func take_damage(amount: float) -> void:
	if amount <= 0.0 or current_health <= 0.0:
		return

	current_health = maxf(current_health - amount, 0.0)
	health_changed.emit(current_health, max_health)

	print("Arin health: ", current_health, "/", max_health)

	if current_health <= 0.0:
		print("Arin has been defeated!")
