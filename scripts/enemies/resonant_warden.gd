extends CharacterBody2D

signal health_changed(current_health: float, max_health: float)
signal boss_defeated

@export var player: CharacterBody2D
@export var  detection_radius: float = 260.0

const MAX_HEALTH: float = 300.0

const SONIC_WAVE_DAMAGE: float = 15.0
const CHARGE_DAMAGE: float = 20.0
const EXPLOSION_DAMAGE: float = 25.0

const ATTACK_RECOVERY: float = 1.0

enum BossState {
	IDLE,
	WINDUP,
	CHARGING,
	RECOVER,
	DEFEATED
}

var current_state: BossState = BossState.IDLE

var current_health: float = MAX_HEALTH
var phase_two: bool = false
var is_dying: bool = false

var state_timer: float = 0.0
var next_attack: int = 0
var active_attack: int = 0

var charge_direction: Vector2 = Vector2.ZERO
var charge_speed: float = 240.0

var charge_has_hit: bool = false

var hit_flash_time: float = 0.0 

@onready var boss_visual: ColorRect = $BossVisual


func _ready() -> void:
	add_to_group("enemies")
	boss_visual.modulate = Color.WHITE
	print("THE RESONANT WARDEN HAS AWAKENED!")

func _physics_process(delta: float) -> void:
	if is_dying or player == null:
		return

	var player_health = player.get("current_health")
	if player_health != null and float(player_health) <= 0.0:
		velocity = Vector2.ZERO
		return

	var distance := global_position.distance_to(player.global_position)

	match  current_state:
		BossState.IDLE:
			velocity = Vector2.ZERO
			if distance <= detection_radius:
				_begin_attack()

		BossState.WINDUP:
			velocity = Vector2.ZERO
			state_timer -= delta
			if state_timer <= 0.0:
				_execute_attack()

		BossState.CHARGING:
			_update_charge(delta)

		BossState.RECOVER:
			velocity = Vector2.ZERO
			state_timer -= delta
			if state_timer <= 0.0:
				current_state = BossState.IDLE
				boss_visual.modulate= Color.WHITE

		BossState.DEFEATED:
			velocity = Vector2.ZERO

func _begin_attack() -> void:
	current_state = BossState.WINDUP
	active_attack = next_attack

	match active_attack:
		0:
			print("Warden prepares a Sonic Wave!")
			state_timer = 0.8
		1:
			print("Warden prepares to Charge!")
			state_timer = 0.5
		2:
			print("Warden prepares a Sound Explosion!")
			state_timer = 0.9

	if phase_two:
		state_timer *= 0.7

func _execute_attack() -> void:
	next_attack = (next_attack + 1) % 3

	match active_attack:
		0:
			_sonic_wave()
		1:
			_start_charge()
		2:
			_sound_explosion()

func _sonic_wave() -> void:
	print("WARDEN: SONIC WAVE!")
	boss_visual.modulate = Color.CYAN

	var wave_range: float = 180.0
	var damage: float = SONIC_WAVE_DAMAGE

	if phase_two:
		wave_range = 220.0
		damage = 20.0

	if global_position.distance_to(player.global_position) <= wave_range:
		_damage_player(damage)

	_recover()

func _start_charge() -> void:
	print("WARDEN: CHARGE ATTACK!")
	boss_visual.modulate = Color.ORANGE

	charge_direction = global_position.direction_to(player.global_position)
	charge_has_hit = false
	charge_speed = 240.0 if not phase_two else 310.0

	state_timer = 0.7 if not phase_two else 0.9
	current_state = BossState.CHARGING

func _update_charge(delta: float) -> void:
	state_timer -= delta

	velocity = charge_direction * charge_speed
	move_and_slide()

	if not charge_has_hit:
		if global_position.distance_to(player.global_position) <= 42.0:
			_damage_player(CHARGE_DAMAGE if not phase_two else 25.0)
			charge_has_hit = true

	if state_timer <= 0.0:
		velocity = Vector2.ZERO
		_recover()

func _sound_explosion() -> void:
	print("WARDEN: SOUND EXPLOSION!")
	boss_visual.modulate = Color.MEDIUM_PURPLE

	var explosion_range: float = 110.0
	var damage: float = EXPLOSION_DAMAGE

	if phase_two:
		explosion_range = 145.0
		damage = 30.0

	if global_position.distance_to(player.global_position) <= explosion_range:
		_damage_player(damage)

	_recover()

func _damage_player(amount: float) -> void:
	if player != null and player.has_method("take_damage"):
		player.call("take_damage", amount, global_position)

func _recover() -> void:
	current_state = BossState.RECOVER
	state_timer = ATTACK_RECOVERY

func take_damage(amount: float, _source_position: Vector2 = Vector2.ZERO) -> void:
	if amount <= 0.0 or is_dying:
		return

	current_health = maxf(current_health - amount, 0.0)
	health_changed.emit(current_health, MAX_HEALTH)

	boss_visual.modulate = Color.RED
	hit_flash_time = 0.12

	print("Warden health: ", current_health, "/", MAX_HEALTH)

	if current_health <= MAX_HEALTH * 0.5 and not phase_two:
		phase_two = true
		print("WARDEN ENTERS PHASE TWO!")

	if current_health <= 0.0:
		_die()

func _process(delta: float) -> void:
	if hit_flash_time > 0.0:
		hit_flash_time -= delta

		if hit_flash_time <= 0.0 and not is_dying:
			boss_visual.modulate = Color.WHITE

func _die() -> void:
	if is_dying:
		return

	is_dying = true
	current_state = BossState.DEFEATED

	set_physics_process(false)

	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0

	$CollisionShape2D.set_deferred("disabled", true)
	$DetectionArea/CollisionShape2D.set_deferred("disabled", true)

	boss_defeated.emit()
	print("THE RESONANT WARDEN HAS FALLEN!")

	var death_tween := create_tween()

	death_tween.tween_property(
		boss_visual,
		"modulate",
		Color(1.0, 1.0, 1.0, 0.0),
		1.0
	)

	death_tween.parallel().tween_property(
		boss_visual,
		"scale",
		Vector2.ZERO,
		1.0
	)

	death_tween.finished.connect(queue_free)
