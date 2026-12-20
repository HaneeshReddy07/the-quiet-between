extends  CharacterBody2D

@export var player: CharacterBody2D
@export var move_speed: float = 70.0
@onready var line_of_sight: RayCast2D = $LineOfSight

@export_range(0.0, 1.0, 0.01) 
var hearing_threshold: float = 0.10

const SEARCH_DURATION: float = 4.0
const SEARCH_RADIUS: float = 60.0

const PATROL_DISTANCE: float = 80.0
const PATROL_SPEED: float = 35.0

var is_investigating: bool = false
var sound_position: Vector2 = Vector2.ZERO

var is_searching: bool = false
var search_target : Vector2 = Vector2.ZERO
var search_time_left: float = 0.0

var patrol_origin: Vector2 = Vector2.ZERO
var patrol_target: Vector2 = Vector2.ZERO
var patrol_direction: float = 1.0

func _ready() -> void:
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
	is_investigating = true
	is_searching = false

	print("SoundSeeker heard: ",sample.display_name)


func _physics_process(delta: float) -> void:
	if player != null:
		if $DetectionArea.overlaps_body(player) and _can_see_player():
			sound_position = player.global_position
			is_investigating = true
			is_searching = false

	if is_investigating:
		var distance := global_position.distance_to(sound_position)

		if distance <= 8.0:
			velocity = Vector2.ZERO
			is_investigating = false
			is_searching = true
			search_time_left = SEARCH_DURATION
			_choose_search_target()
			print("SoundSeeker is searching...")
			return

		velocity = global_position.direction_to(sound_position) * move_speed
		move_and_slide()
		return

	if is_searching:
		search_time_left -= delta

		if search_time_left <= 0.0:
			velocity = Vector2.ZERO
			is_searching = false
			print("SoundSeeker stopped searching.")
			return

		if global_position.distance_to(search_target) <= 8.0:
			_choose_search_target()

		velocity = global_position.direction_to(search_target) * move_speed * 0.6
		move_and_slide()
		return

	if patrol_direction > 0.0:
		if global_position.x >= patrol_target.x:
			patrol_direction = -1.0
	elif patrol_direction < 0.0:
		if global_position.x <= patrol_origin.x:
			patrol_direction = 1.0

	velocity = Vector2(patrol_direction * PATROL_SPEED, 0.0)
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
