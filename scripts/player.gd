extends CharacterBody2D

signal health_changed(current_health: float, max_health: float)

var max_health: float = 100.0
var current_health: float = 100.0


@export var speed: float = 150.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var last_direction: Vector2 = Vector2.DOWN

const ATTACK_DAMAGE: float = 20.0
const ATTACK_RANGE: float = 48.0
const ATTACK_COOLDOWN: float =  0.5

var attack_cooldown_left: float = 0.0

func _physics_process(_delta: float) -> void:

	if attack_cooldown_left > 0.0:
		attack_cooldown_left = maxf(attack_cooldown_left - _delta, 0.0)


	if current_health <= 0.0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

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

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		_try_attack()


func _try_attack() -> void:
	if current_health <= 0.0:
		return

	if attack_cooldown_left > 0.0:
		return

	attack_cooldown_left = ATTACK_COOLDOWN

	var attack_direction := last_direction.normalized()

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue

		if not enemy.has_method("take_damage"):
			continue

		var offset: Vector2 = enemy.global_position - global_position

		if offset.length() > ATTACK_RANGE:
			continue

		if offset.length() == 0.0:
			continue

		if attack_direction.dot(offset.normalized()) < 0.25:
			continue

		enemy.take_damage(ATTACK_DAMAGE)
		print("Arin attacks SoundSeeker!")
