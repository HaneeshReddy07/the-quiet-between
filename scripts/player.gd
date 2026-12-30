extends CharacterBody2D

signal health_changed(current_health: float, max_health: float)

var max_health: float = 150.0
var current_health: float = 150.0


@export var speed: float = 150.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	add_to_group("player")

var last_direction: Vector2 = Vector2.DOWN

const ATTACK_DAMAGE: float = 20.0
const ATTACK_RANGE: float = 48.0
const ATTACK_COOLDOWN: float =  0.5

var attack_cooldown_left: float = 0.0

const KNOCKBACK_FORCE: float = 260.0
const KNOCKBACK_DECAY: float = 1000.0

var knockback_velocity: Vector2 = Vector2.ZERO
var hit_flash_time_left: float = 0.0

var ui_blocking_input: bool = false

func set_ui_blocking(blocking: bool) -> void:
	ui_blocking_input = blocking

func _physics_process(_delta: float) -> void:



	if attack_cooldown_left > 0.0:
		attack_cooldown_left = maxf(attack_cooldown_left - _delta, 0.0)


	if current_health <= 0.0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if not ui_blocking_input and Input.is_action_just_pressed("attack"):
		if get_viewport().gui_get_hovered_control() == null:
			_try_attack()

	var input_vector: Vector2 = Vector2.ZERO
	if not ui_blocking_input:
		input_vector = Input.get_vector(
			"move_left",
			"move_right",
			"move_up",
			"move_down"
		)

	knockback_velocity = knockback_velocity.move_toward(
		Vector2.ZERO,
		KNOCKBACK_DECAY * _delta
	)

	velocity = input_vector * speed + knockback_velocity
	move_and_slide()

	if input_vector != Vector2.ZERO:
		last_direction = input_vector
		play_animation("walk_" + get_direction(input_vector))
	else:
		play_animation("idle_" + get_direction(last_direction))


func _process(delta: float) -> void:
	if hit_flash_time_left > 0.0:
		hit_flash_time_left -= delta

		if hit_flash_time_left <= 0.0:
			anim.modulate = Color.WHITE

func get_direction(input_vector: Vector2) -> String:
	if abs(input_vector.x) > abs(input_vector.y):
		return "right" if input_vector.x > 0 else "left"
	else:
		return "down" if input_vector.y > 0 else "up"


func play_animation(animation_name: String) -> void:
	if anim.animation != animation_name:
		anim.play(animation_name)

func heal(amount: float) -> bool:
	if amount <= 0.0 or current_health <= 0.0 or current_health >= max_health:
		return false
	current_health = minf(current_health + amount, max_health)
	anim.modulate = Color(0.55, 1.0, 0.78, 1.0)
	hit_flash_time_left = 0.16
	health_changed.emit(current_health, max_health)
	print("Arin healed: ", current_health, "/", max_health)
	return true

func take_damage(amount: float, source_position: Vector2 = Vector2.ZERO) -> void:
	if amount <= 0.0 or current_health <= 0.0:
		return

	var final_damage: float = amount
	if InventoryManager.has_item(&"protective_gear", 1):
		final_damage = amount * 0.8

	current_health = maxf(current_health - final_damage, 0.0)

	var knockback_direction := (global_position - source_position).normalized()

	if knockback_direction == Vector2.ZERO:
		knockback_direction = -last_direction.normalized()

	knockback_velocity = knockback_direction * KNOCKBACK_FORCE

	anim.modulate = Color(1.0, 0.3, 0.3, 1.0)
	hit_flash_time_left = 0.12

	health_changed.emit(current_health, max_health)
	print("Arin health: ", current_health, "/", max_health)

	if current_health<= 0.0:
		print("Arin has been defeated")

func _try_attack() -> void:
	if current_health <= 0.0:
		return

	if attack_cooldown_left > 0.0:
		return

	var enemies = get_tree().get_nodes_in_group("enemies")

	print("ATTACK INPUT DETECTED!")
	print("Enemies found: ", enemies.size())

	var hit_enemy := false
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue

		if not enemy.has_method("take_damage"):
			continue

		var offset: Vector2 = enemy.global_position - global_position
		var distance := offset.length()

		print("Enemy distance: ", distance)

		if distance > ATTACK_RANGE or distance == 0.0:
			continue

		var attack_direction := last_direction.normalized()

		if attack_direction.dot(offset.normalized()) < 0.25:
			print("Enemy is not in front of Arin.")
			continue

		var dmg := ATTACK_DAMAGE + (10.0 if InventoryManager.has_item(&"sound_amplifier", 1) else 0.0)
		enemy.take_damage(dmg, global_position)
		hit_enemy = true
		print("Arin attacks SoundSeeker!")

	if not hit_enemy:
		print("Attack missed!")

	attack_cooldown_left = ATTACK_COOLDOWN
