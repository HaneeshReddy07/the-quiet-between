extends Control
class_name DialogueBox

signal dialogue_closed

const PANEL_BG := Color(0.05, 0.08, 0.12, 0.96)
const BORDER_COLOR := Color(0.45, 0.85, 0.76, 0.95)
const ACCENT := Color(0.45, 0.85, 0.76, 1.0)
const TEXT_PRIMARY := Color(0.92, 0.96, 0.99, 1.0)
const TEXT_MUTED := Color(0.60, 0.70, 0.78, 1.0)

var _panel: PanelContainer
var _speaker_label: Label
var _body_label: Label
var _is_showing: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_panel.visible = false


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 80.0
	_panel.offset_top = -185.0
	_panel.offset_right = -80.0
	_panel.offset_bottom = -64.0
	_panel.add_theme_stylebox_override("panel", _make_box(PANEL_BG, BORDER_COLOR, 2, 10, 18, 14))
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)

	_speaker_label = Label.new()
	_speaker_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speaker_label.add_theme_font_size_override("font_size", 14)
	_speaker_label.add_theme_color_override("font_color", ACCENT)
	top_row.add_child(_speaker_label)

	var close_btn := Button.new()
	close_btn.text = "CLOSE [SPACE]"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 11)
	close_btn.pressed.connect(hide_dialogue)
	top_row.add_child(close_btn)

	_body_label = Label.new()
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.add_theme_font_size_override("font_size", 15)
	_body_label.add_theme_color_override("font_color", TEXT_PRIMARY)
	vbox.add_child(_body_label)

	var hint := Label.new()
	hint.text = "ECHO RECORDER TRANSCRIPT"
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", TEXT_MUTED)
	vbox.add_child(hint)


func show_dialogue(speaker: String, message: String) -> void:
	_speaker_label.text = speaker.to_upper()
	_body_label.text = message
	_panel.visible = true
	_is_showing = true


func hide_dialogue() -> void:
	if not _is_showing:
		return
	_is_showing = false
	_panel.visible = false
	dialogue_closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if _is_showing and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
		hide_dialogue()
		get_viewport().set_input_as_handled()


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
