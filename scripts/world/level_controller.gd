extends Node2D
class_name LevelController

@export var level_id: StringName = &"forgotten_city"
@export var objective_text: String = "Explore the ruins and open the path forward."
@export var storm_sample: SoundSample

@onready var player: CharacterBody2D = $Player
@onready var sound_player: AudioStreamPlayer2D = $SoundPlayer
@onready var hud_root: Control = $HUD/HUDRoot
@onready var message_label: Label = $HUD/HUDRoot/MessageLabel
@onready var hint_label: Label = $HUD/HUDRoot/HintLabel
@onready var game_over_panel: Control = $HUD/HUDRoot/GameOverPanel
@onready var restart_button: Button = $HUD/HUDRoot/GameOverPanel/CenterContainer/VBoxContainer/RestartButton
@onready var inventory_ui: InventoryUI = $HUD/HUDRoot/InventoryUI

var player_health_label: Label
var player_health_bar: ProgressBar
var level_banner_label: Label
var objective_label: Label

# Optional final-boss nodes (used automatically in Level 5: Last Signal)
var boss_node: Node = null
var boss_health_label: Label = null
var boss_health_bar: ProgressBar = null
var victory_dialog: AcceptDialog = null


func _ready() -> void:
	GameState.current_level_id = level_id

	if GameState.has_checkpoint and GameState.checkpoint_level_id == level_id:
		player.global_position = GameState.checkpoint_position
	if GameState.saved_player_health > 0.0:
		player.current_health = minf(GameState.saved_player_health, player.max_health)

	player.health_changed.connect(_on_player_health_changed)
	restart_button.pressed.connect(_on_restart_pressed)
	SoundInventoryManager.sound_emitted.connect(_on_sound_emitted)
	GameState.checkpoint_activated.connect(_on_checkpoint_activated)

	if inventory_ui != null:
		inventory_ui.set_player(player)
		inventory_ui.visibility_toggled.connect(player.set_ui_blocking)

	game_over_panel.hide()
	message_label.hide()
	_setup_hud()
	_setup_boss_if_present()
	_show_level_banner()


func _setup_hud() -> void:
	player_health_label = Label.new()
	player_health_label.position = Vector2(16, 12)
	player_health_label.text = "ARIN — %d / %d HP" % [roundi(player.current_health), roundi(player.max_health)]
	hud_root.add_child(player_health_label)

	player_health_bar = ProgressBar.new()
	player_health_bar.position = Vector2(16, 38)
	player_health_bar.size = Vector2(220, 18)
	player_health_bar.max_value = player.max_health
	player_health_bar.value = player.current_health
	player_health_bar.show_percentage = false
	hud_root.add_child(player_health_bar)

	objective_label = Label.new()
	objective_label.position = Vector2(16, 64)
	objective_label.text = "OBJECTIVE: " + objective_text
	objective_label.add_theme_font_size_override("font_size", 13)
	objective_label.add_theme_color_override("font_color", Color(0.62, 0.88, 0.82, 1.0))
	hud_root.add_child(objective_label)

	level_banner_label = Label.new()
	level_banner_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	level_banner_label.offset_top = 86.0
	level_banner_label.offset_bottom = 130.0
	level_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_banner_label.add_theme_font_size_override("font_size", 24)
	level_banner_label.add_theme_color_override("font_color", Color(0.90, 0.96, 1.0, 1.0))
	level_banner_label.text = GameState.get_level_display_name(level_id).to_upper()
	hud_root.add_child(level_banner_label)

	hint_label.text = "CONTROLS: R = RAIN | F = WIND | E = STORM | C = COMBINE | I = PACK"
	hint_label.show()
	hint_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.offset_left = 10
	hint_label.offset_top = -60
	hint_label.offset_right = -10
	hint_label.offset_bottom = -10

	game_over_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$HUD/HUDRoot/GameOverPanel/DimBackground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$HUD/HUDRoot/GameOverPanel/CenterContainer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	restart_button.text = "RESTART"
	restart_button.custom_minimum_size = Vector2(180, 44)


func _setup_boss_if_present() -> void:
	boss_node = get_node_or_null("ResonantWarden")
	if boss_node == null:
		return

	if boss_node.has_signal("health_changed"):
		boss_node.health_changed.connect(_on_boss_health_changed)
	if boss_node.has_signal("boss_defeated"):
		boss_node.boss_defeated.connect(_on_boss_defeated)

	boss_health_label = Label.new()
	boss_health_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	boss_health_label.offset_top = 12.0
	boss_health_label.offset_bottom = 36.0
	boss_health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_health_label.text = "THE RESONANT WARDEN — 120 / 120 HP"
	hud_root.add_child(boss_health_label)

	boss_health_bar = ProgressBar.new()
	boss_health_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_health_bar.offset_left = -150.0
	boss_health_bar.offset_top = 38.0
	boss_health_bar.offset_right = 150.0
	boss_health_bar.offset_bottom = 58.0
	boss_health_bar.max_value = 120.0
	boss_health_bar.value = 120.0
	boss_health_bar.show_percentage = false
	hud_root.add_child(boss_health_bar)

	victory_dialog = AcceptDialog.new()
	victory_dialog.title = "VICTORY!"
	victory_dialog.dialog_text = "THE RESONANT WARDEN HAS FALLEN!\n\nThe Last Signal echoes across the ruins.\nYou found your sister's frequency.\n\nTHANK YOU FOR PLAYING MURMURWAKE!"
	victory_dialog.ok_button_text = "PLAY AGAIN"
	victory_dialog.confirmed.connect(_on_victory_play_again)
	add_child(victory_dialog)


func _show_level_banner() -> void:
	level_banner_label.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(level_banner_label, "modulate:a", 1.0, 0.4)
	tween.tween_interval(2.2)
	tween.tween_property(level_banner_label, "modulate:a", 0.0, 0.6)


func _unhandled_input(event: InputEvent) -> void:
	if inventory_ui != null and inventory_ui.is_open():
		return

	if event.is_action_pressed("combine_sounds"):
		if SoundInventoryManager.combine_sounds(&"rain", &"wind", storm_sample):
			_show_message("Combined Rain + Wind into Storm!")
		else:
			_show_message("Need both Rain and Wind to combine.")
	elif event.is_action_pressed("emit_sound"):
		if not SoundInventoryManager.emit_sound(&"storm"):
			_show_message("No Storm sound in Echo Recorder.")
	elif event.is_action_pressed("emit_wind"):
		if not SoundInventoryManager.emit_sound(&"wind"):
			_show_message("No Wind sound in Echo Recorder.")
	elif event.is_action_pressed("emit_rain"):
		if not SoundInventoryManager.emit_sound(&"rain"):
			_show_message("No Rain sound in Echo Recorder.")


func _on_sound_emitted(sample: SoundSample) -> void:
	if sample == null:
		return
	if sample.audio_stream != null and sound_player != null:
		sound_player.stream = sample.audio_stream
		sound_player.global_position = player.global_position
		sound_player.play()
	match sample.sample_id:
		&"storm":
			_show_message("A storm is raging!")
		&"wind":
			_show_message("The wind howls.")
		&"rain":
			_show_message("Rain is falling.")


func _on_checkpoint_activated(_lvl: StringName, _pos: Vector2) -> void:
	_show_message("Resonance Checkpoint activated!")


func _show_message(message: String) -> void:
	message_label.text = message
	message_label.show()
	await get_tree().create_timer(2.8).timeout
	if is_instance_valid(message_label) and message_label.text == message:
		message_label.hide()


func _on_player_health_changed(current_health: float, max_health: float) -> void:
	player_health_bar.max_value = max_health
	player_health_bar.value = current_health
	player_health_label.text = "ARIN — %d / %d HP" % [roundi(current_health), roundi(max_health)]
	if current_health <= 0.0:
		if inventory_ui != null and inventory_ui.is_open():
			inventory_ui.close_inventory()
		game_over_panel.show()


func _on_boss_health_changed(current_health: float, max_health: float) -> void:
	if boss_health_bar != null:
		boss_health_bar.max_value = max_health
		boss_health_bar.value = current_health
	if boss_health_label != null:
		boss_health_label.text = "THE RESONANT WARDEN — %d / %d HP" % [roundi(current_health), roundi(max_health)]


func _on_boss_defeated() -> void:
	GameState.mark_level_completed(level_id)
	if boss_health_bar != null:
		boss_health_bar.hide()
	if boss_health_label != null:
		boss_health_label.hide()
	if victory_dialog != null:
		victory_dialog.popup_centered()


func _on_victory_play_again() -> void:
	GameState.saved_player_health = player.max_health
	GameState.go_to_level(&"forgotten_city", player.max_health)


func _on_restart_pressed() -> void:
	GameState.saved_player_health = player.max_health
	get_tree().reload_current_scene()

	
