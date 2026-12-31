extends Control

const BG_COLOR := Color(0.03, 0.05, 0.08, 1.0)
const PANEL_BG := Color(0.06, 0.09, 0.13, 0.96)
const BORDER_COLOR := Color(0.24, 0.36, 0.45, 0.95)
const ACCENT := Color(0.45, 0.85, 0.76, 1.0)
const TEXT_PRIMARY := Color(0.92, 0.96, 0.99, 1.0)
const TEXT_MUTED := Color(0.56, 0.65, 0.74, 1.0)

var _continue_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_menu()


func _build_menu() -> void:
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(420, 360)
	card.add_theme_stylebox_override("panel", _make_box(PANEL_BG, BORDER_COLOR, 2, 12, 32, 28))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	var title := Label.new()
	title.text = "MURMURWAKE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", TEXT_PRIMARY)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "THE SILENCE TOOK EVERY SOUND. FIND HER VOICE."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", ACCENT)
	vbox.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 12)
	vbox.add_child(spacer)

	var new_game_btn := _make_button("NEW GAME", _on_new_game_pressed)
	vbox.add_child(new_game_btn)

	_continue_btn = _make_button("CONTINUE", _on_continue_pressed)
	_continue_btn.disabled = not SaveManager.has_save()
	vbox.add_child(_continue_btn)

	var quit_btn := _make_button("QUIT", _on_quit_pressed)
	vbox.add_child(quit_btn)

	var footer := Label.new()
	footer.text = "WASD Move  |  Click Attack  |  R / F / C / E Sounds  |  I Pack"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override("font_color", TEXT_MUTED)
	vbox.add_child(footer)


func _make_button(label_text: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(220, 44)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", TEXT_PRIMARY)
	btn.add_theme_color_override("font_hover_color", ACCENT)
	btn.add_theme_stylebox_override("normal", _make_box(Color(0.09, 0.13, 0.19, 0.96), BORDER_COLOR, 1, 8, 14, 8))
	btn.add_theme_stylebox_override("hover", _make_box(Color(0.12, 0.21, 0.28, 1.0), ACCENT, 2, 8, 14, 8))
	btn.add_theme_stylebox_override("disabled", _make_box(Color(0.06, 0.08, 0.11, 0.7), Color(0.18, 0.22, 0.27, 0.5), 1, 8, 14, 8))
	btn.pressed.connect(callback)
	return btn


func _on_new_game_pressed() -> void:
	SaveManager.delete_save()
	InventoryManager.items.clear()
	SoundInventoryManager.collected_sounds.clear()
	GameState.completed_levels.clear()
	GameState.has_checkpoint = false
	GameState.checkpoint_level_id = &""
	GameState.saved_player_health = 150.0
	GameState.go_to_level(&"forgotten_city", 150.0)


func _on_continue_pressed() -> void:
	if not SaveManager.load_game():
		_continue_btn.disabled = true


func _on_quit_pressed() -> void:
	get_tree().quit()


func _make_box(bg: Color, border: Color, border_w: int, radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(border_w)
	box.set_corner_radius_all(radius)
	box.content_margin_left = pad_x
	box.content_margin_right = pad_x
	box.content_margin_top = pad_y
	box.content_margin_bottom = pad_y
	return box

