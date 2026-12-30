extends Node2D

@export var storm_sample: SoundSample

@onready var player: CharacterBody2D = $Player
@onready var game_over_panel: Control = $HUD/HUDRoot/GameOverPanel
@onready var restart_button: Button = $HUD/HUDRoot/GameOverPanel/CenterContainer/VBoxContainer/RestartButton
@onready var resonant_warden = $ResonantWarden
@onready var boss_health_bar: ProgressBar = $HUD/HUDRoot/BossHealthBar
@onready var boss_health_label: Label = $HUD/HUDRoot/BossHealthLabel
@onready var inventory_ui: InventoryUI = $HUD/HUDRoot/InventoryUI

var player_health_label: Label
var player_health_bar: ProgressBar
var victory_dialog: AcceptDialog

func _ready() -> void:
	print("MURMURWAKE is running!")

	victory_dialog = AcceptDialog.new()
	victory_dialog.title = "VICTORY!"
	victory_dialog.dialog_text = "THE RESONANT WARDEN HAS FALLEN!\n\nYOU SAVED MURMURWAKE!"
	victory_dialog.ok_button_text = "CONTINUE"
	add_child(victory_dialog)

	player.health_changed.connect(_on_player_health_changed)
	restart_button.pressed.connect(_on_restart_button_pressed)
	resonant_warden.health_changed.connect(_on_boss_health_changed)
	resonant_warden.boss_defeated.connect(_on_boss_defeated)

	boss_health_bar.max_value = 120.0
	boss_health_bar.value = 120.0
	boss_health_label.text = "THE RESONANT WARDEN — 120 HP"
	game_over_panel.hide()
	_setup_player_health_hud()
	_fix_game_over_layout()

	if inventory_ui != null:
		inventory_ui.set_player(player)
		inventory_ui.visibility_toggled.connect(player.set_ui_blocking)

	SoundInventoryManager.sound_emitted.connect(_on_sound_emitted)

	$HUD/HUDRoot/MessageLabel.hide()

	var hint_label: Label = $HUD/HUDRoot/HintLabel

	hint_label.text = "CONTROLS: R = RAIN | F = WIND | E = STORM | C = COMBINE | I = PACK"
	hint_label.show()

	hint_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.offset_left = 10
	hint_label.offset_top = -60
	hint_label.offset_right = -10
	hint_label.offset_bottom = -10

func _unhandled_input(event: InputEvent) -> void:
	if inventory_ui != null and inventory_ui.is_open():
		return

	if event.is_action_pressed("combine_sounds"):
		var _combined: bool = SoundInventoryManager.combine_sounds(
			&"rain",
			&"wind",
			storm_sample
		)

		if _combined:
			print("Combined Rain + Wind: Storm")
		else:
			print("Cannot combine sounds. Check your inventory.")

	elif event.is_action_pressed("emit_sound"):
		if SoundInventoryManager.emit_sound(&"storm"):
			print("Emitting sound: Storm")
		else:
			print("No Storm sound available in inventory.")

	elif event.is_action_pressed("emit_wind"):
		if SoundInventoryManager.emit_sound(&"wind"):
			print("Emitting sound: Wind")
		else:
			print("No Wind sound available in inventory.")

	elif event.is_action_pressed("emit_rain"):
		if SoundInventoryManager.emit_sound(&"rain"):
			print("Emitting sound: Rain")
		else:
			print("No Rain sound available in inventory.")

func _on_sound_emitted(sample: SoundSample) -> void:
	if sample == null:
		return

	var message := ""

	match sample.sample_id:
		&"storm":
			message = "A storm is raging!"
		&"wind":
			message = "The wind howls."
		&"rain":
			message = "Rain is falling."

	if sample.audio_stream == null:
		print("No audio file assigned for: ", sample.display_name)
		return

	$SoundPlayer.stream = sample.audio_stream
	$SoundPlayer.global_position = $Player.global_position
	$SoundPlayer.play()

	if message != "":
		_show_message(message)

func _show_message(message: String) -> void:
	$HUD/HUDRoot/MessageLabel.text = message
	$HUD/HUDRoot/MessageLabel.show()

	await get_tree().create_timer(3.0).timeout

	if $HUD/HUDRoot/MessageLabel.text == message:
		$HUD/HUDRoot/MessageLabel.hide()

func _on_player_health_changed(current_health: float, max_health: float) -> void:
	if player_health_bar != null:
		player_health_bar.max_value = max_health
		player_health_bar.value = current_health
	if player_health_label != null:
		player_health_label.text = "ARIN — %d / %d HP" % [roundi(current_health), roundi(max_health)]

	if current_health <= 0.0:
		if inventory_ui != null and inventory_ui.is_open():
			inventory_ui.close_inventory()
		game_over_panel.show()
		print("GAME OVER - SIGNAL LOST")

func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_boss_health_changed(current_health: float, max_health: float) -> void:
	boss_health_bar.max_value = max_health
	boss_health_bar.value = current_health

	boss_health_label.text = "THE RESONANT WARDEN — %d / %d HP" % [
		roundi(current_health),
		roundi(max_health)
	]

func _on_boss_defeated() -> void:
	boss_health_bar.hide()
	boss_health_label.hide()
	print("BOSS DEFEATED — VICTORY!")
	victory_dialog.popup_centered()

func _setup_player_health_hud() -> void:
	var hud_root: Control = $HUD/HUDRoot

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

func _fix_game_over_layout() -> void:
	game_over_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$HUD/HUDRoot/GameOverPanel/DimBackground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$HUD/HUDRoot/GameOverPanel/CenterContainer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	restart_button.text = "RESTART"
	restart_button.custom_minimum_size = Vector2(180, 44)
