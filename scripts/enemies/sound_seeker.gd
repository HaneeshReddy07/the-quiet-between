extends  CharacterBody2D


@export var player: CharacterBody2D
@export var move_speed: float = 70.0
@onready var line_of_sight: RayCast2D = $LineOfSight

@export_range(0.0, 1.0, 0.01) 
var hearing_threshold: float = 0.10

const SEARCH_DURATION: float = 4.0
const SEARCH_RADIUS: float = 60.0

const SUSPICIOUS_DURATION: float = 2.0
const SUSPICIOUS_THRESHOLD: float = 0.30

const ATTACK_RANGE: float = 32.0
const ATTACK_COOLDOWN: float = 1.5
const ATTACK_DAMAGE: float = 10.0

const PATROL_DISTANCE: float = 80.0
const PATROL_SPEED: float = 35.0

enum EnemyState {
	PATROL,
	SUSPICIOUS,
	CHASE,
	INVESTIGATE,
	SEARCH,
	ATTACK
}

var current_state: EnemyState = EnemyState.PATROL

var is_investigating: bool = false
var sound_position: Vector2 = Vector2.ZERO

var is_searching: bool = false
var search_target : Vector2 = Vector2.ZERO
var search_time_left: float = 0.0

var suspicious_time_left: float = 0.0
var attack_cooldown_left: float = 0.0

var max_health: float = 50.0
var current_health: float = 50.0

const KNOCKBACK_FORCE: float = 180.0
const KNOCKBACK_DECAY: float = 900.0

var knockback_velocity: Vector2 = Vector2.ZERO
var hit_flash_time_left: float = 0.0
var is_dying: bool = false

func take_damage(amount: float, source_position: Vector2 = Vector2.ZERO) -> void:
	if amount <= 0.0 or current_health <= 0.0 or is_dying:
		return

	current_health = maxf(current_health - amount, 0.0)
	print("SoundSeeker health: ", current_health, "/", max_health)

	if current_health <= 0.0:
		_die()
		return

	var direction := (global_position - source_position).normalized()

	if direction == Vector2.ZERO:
		direction = Vector2.LEFT

	knockback_velocity = direction * KNOCKBACK_FORCE

	$EnemyVisual.modulate = Color(1.0, 0.3, 0.3, 1.0)
	hit_flash_time_left = 0.12

func _process(delta: float) -> void:
	if hit_flash_time_left > 0.0:
		hit_flash_time_left -= delta

		if hit_flash_time_left <= 0.0 and not is_dying:
			$EnemyVisual.modulate = Color.WHITE

func _die() -> void:
	is_dying = true
	set_physics_process(false)

	velocity = Vector2.ZERO
	knockback_velocity = Vector2.ZERO

	collision_layer = 0
	collision_mask = 0

	$CollisionShape2D.set_deferred("disabled", true)
	$DetectionArea/CollisionShape2D.set_deferred("disabled", true)

	var death_tween := create_tween()
	death_tween.tween_property(
		$EnemyVisual,
		"modulate",
		Color(1.0, 1.0, 1.0, 0.0),
		0.4
	)

	death_tween.parallel().tween_property(
		$EnemyVisual,
		"scale",
		Vector2.ZERO,
		0.4
	)

	death_tween.finished.connect(queue_free)

	print("SoundSeeker defeated!")

var patrol_origin: Vector2 = Vector2.ZERO
var patrol_target: Vector2 = Vector2.ZERO
var patrol_direction: float = 1.0

func _ready() -> void:
	add_to_group("enemies")
	SoundInventoryManager.sound_emitted.connect(_on_sound_emitted)
	patrol_origin = global_position
	patrol_target = patrol_origin + Vector2(PATROL_DISTANCE, 0.0)


func _on_sound_emitted(sample: SoundSample) -> void:
	if sample == null:
		return

	if player == null:
		return

	if sample.disturbance < hearing_threshold:
		return

	sound_position = player.global_position
	
	is_searching = false
	if sample.disturbance < SUSPICIOUS_THRESHOLD:
		is_investigating = false
		current_state = EnemyState.SUSPICIOUS
		suspicious_time_left = SUSPICIOUS_DURATION
		velocity = Vector2.ZERO
		print("SoundSeeker heard somthing faint...")
	else:
		is_investigating = true
		current_state = EnemyState.INVESTIGATE
		print("SoundSeeker heard: ",sample.display_name)


func _physics_process(delta: float) -> void:

	if player != null and player.current_health <= 0.0:
		velocity = Vector2.ZERO
		return

	knockback_velocity = knockback_velocity.move_toward(
		Vector2.ZERO,
		KNOCKBACK_DECAY * delta
	)

	if player != null:
		if $DetectionArea.overlaps_body(player) and _can_see_player():
			sound_position = player.global_position
			is_investigating = true
			is_searching = false
			if global_position.distance_to(player.global_position) <= ATTACK_RANGE:
				current_state = EnemyState.ATTACK
			else:
				current_state = EnemyState.CHASE

	if current_state == EnemyState.SUSPICIOUS:
		suspicious_time_left -= delta
		velocity = knockback_velocity
		move_and_slide()

		if suspicious_time_left <= 0.0:
			is_investigating = true
			current_state = EnemyState.INVESTIGATE
			print("SoundSeeker is investigating the faint sound...")

		return

	if current_state == EnemyState.ATTACK:
		velocity = knockback_velocity
		move_and_slide()

		if player == null:
			current_state = EnemyState.PATROL
			return

		if global_position.distance_to(player.global_position) > ATTACK_RANGE or not _can_see_player():
			sound_position = player.global_position
			current_state = EnemyState.CHASE
			return

		attack_cooldown_left -= delta

		if attack_cooldown_left <= 0.0:
			player.call("take_damage", ATTACK_DAMAGE, global_position)
			print("SoundSeeker attacks Arin!")
			attack_cooldown_left = ATTACK_COOLDOWN

		return

	if current_state == EnemyState.CHASE or current_state == EnemyState.INVESTIGATE:
		var distance := global_position.distance_to(sound_position)

		if distance <= 8.0:
			velocity = Vector2.ZERO
			is_investigating = false
			is_searching = true
			current_state = EnemyState.SEARCH
			search_time_left = SEARCH_DURATION
			_choose_search_target()
			print("SoundSeeker is searching...")
			return
		velocity = global_position.direction_to(sound_position) * move_speed + knockback_velocity
		move_and_slide()
		return


	if current_state == EnemyState.SEARCH:
		search_time_left -= delta

		if search_time_left <= 0.0:
			velocity = Vector2.ZERO
			is_searching = false
			current_state = EnemyState.PATROL
			print("SoundSeeker stopped searching.")
			return

		if global_position.distance_to(search_target) <= 8.0:
			_choose_search_target()

		velocity = global_position.direction_to(search_target) * move_speed * 0.6 + knockback_velocity
		move_and_slide()
		return


	if current_state != EnemyState.PATROL:
		return

		
	if patrol_direction > 0.0:
		if global_position.x >= patrol_target.x:
			patrol_direction = -1.0
	elif patrol_direction < 0.0:
		if global_position.x <= patrol_origin.x:
			patrol_direction = 1.0

	velocity = Vector2(patrol_direction * PATROL_SPEED, 0.0) + knockback_velocity
	move_and_slide()
func _choose_search_target() -> void:
	var direction := Vector2.from_angle(randf_range(0.0, TAU))
	var offset := direction * randf_range(20.0, SEARCH_RADIUS)
	search_target = sound_position + offset


func _on_detection_area_body_entered(body: Node2D) -> void:
	if body != player:
		return

	if _can_see_player():
		sound_position = player.global_position
		is_investigating = true
		is_searching = false
		current_state = EnemyState.CHASE

		print("SoundSeeker spotted Arin!")
	else:
		print("SoundSeeker cannot see Arin. An obstacle is blocking the view.")

func _can_see_player() -> bool:
	if player == null:
		return false

	line_of_sight.target_position = line_of_sight.to_local(player.global_position)
	line_of_sight.force_raycast_update()
	
	if not line_of_sight.is_colliding():
		
		return false

	return line_of_sight.get_collider() == player
