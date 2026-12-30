extends Control
class_name InventoryUI

signal visibility_toggled(is_open: bool)

enum ActiveTab { INVENTORY, CRAFTING }

const COLOR_DIM := Color(0.03, 0.05, 0.08, 0.68)
const COLOR_PANEL := Color(0.06, 0.09, 0.13, 0.96)
const COLOR_BORDER := Color(0.24, 0.36, 0.45, 0.95)
const COLOR_CARD := Color(0.09, 0.13, 0.19, 0.95)
const COLOR_CARD_EMPTY := Color(0.07, 0.10, 0.14, 0.72)
const COLOR_CARD_SELECTED := Color(0.12, 0.20, 0.27, 0.98)
const COLOR_ACCENT := Color(0.45, 0.85, 0.76, 1.0)
const COLOR_TEXT := Color(0.90, 0.94, 0.97, 1.0)
const COLOR_MUTED := Color(0.56, 0.65, 0.73, 1.0)
const COLOR_WARN := Color(0.92, 0.44, 0.44, 1.0)

var player_ref: Node = null
var _is_open: bool = false
var _active_tab: ActiveTab = ActiveTab.INVENTORY
var _selected_id: StringName = &"wood"
var _panel_tween: Tween
var _toast_tween: Tween

var _pack_btn: Button
var _dim_bg: ColorRect
var _center: CenterContainer
var _panel: PanelContainer
var _inv_tab_btn: Button
var _craft_tab_btn: Button
var _inv_scroll: ScrollContainer
var _craft_scroll: ScrollContainer
var _core_grid: GridContainer
var _extra_label: Label
var _extra_grid: GridContainer
var _empty_banner: PanelContainer
var _craft_list: VBoxContainer
var _insp_icon: TextureRect
var _insp_title: Label
var _insp_qty: Label
var _insp_desc: Label
var _use_btn: Button
var _status_label: Label
var _toast_panel: PanelContainer
var _toast_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_build_ui()

	InventoryManager.item_added.connect(_on_item_added)
	InventoryManager.item_removed.connect(_on_item_removed)

	_refresh_ui()
	_hide_immediate()


func set_player(player: Node) -> void:
	player_ref = player


func is_open() -> bool:
	return _is_open


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		toggle_inventory()
		get_viewport().set_input_as_handled()
	elif _is_open and event.is_action_pressed("ui_cancel"):
		close_inventory()
		get_viewport().set_input_as_handled()


func toggle_inventory() -> void:
	if _is_open:
		close_inventory()
	else:
		open_inventory()


func open_inventory() -> void:
	if _is_open:
		return
	_is_open = true
	_refresh_ui()

	_dim_bg.visible = true
	_dim_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_center.visible = true

	if _panel_tween != null and _panel_tween.is_running():
		_panel_tween.kill()

	_dim_bg.modulate.a = 0.0
	_panel.modulate.a = 0.0
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.94, 0.94)

	_panel_tween = create_tween().set_parallel(true)
	_panel_tween.tween_property(_dim_bg, "modulate:a", 1.0, 0.16)
	_panel_tween.tween_property(_panel, "modulate:a", 1.0, 0.18)
	_panel_tween.tween_property(_panel, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	visibility_toggled.emit(true)


func close_inventory() -> void:
	if not _is_open:
		return
	_is_open = false

	if _panel_tween != null and _panel_tween.is_running():
		_panel_tween.kill()

	_panel.pivot_offset = _panel.size * 0.5
	_panel_tween = create_tween().set_parallel(true)
	_panel_tween.tween_property(_dim_bg, "modulate:a", 0.0, 0.14)
	_panel_tween.tween_property(_panel, "modulate:a", 0.0, 0.14)
	_panel_tween.tween_property(_panel, "scale", Vector2(0.95, 0.95), 0.14)
	_panel_tween.chain().tween_callback(_hide_immediate)
	visibility_toggled.emit(false)


func _hide_immediate() -> void:
	_dim_bg.visible = false
	_dim_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center.visible = false
	_panel.scale = Vector2.ONE


func _build_ui() -> void:
	# Top-right HUD button
	_pack_btn = Button.new()
	_pack_btn.text = "PACK [I]"
	_pack_btn.focus_mode = Control.FOCUS_NONE
	_pack_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_pack_btn.offset_left = -140.0
	_pack_btn.offset_top = 14.0
	_pack_btn.offset_right = -16.0
	_pack_btn.offset_bottom = 48.0
	_pack_btn.add_theme_font_size_override("font_size", 14)
	_pack_btn.add_theme_color_override("font_color", COLOR_TEXT)
	_pack_btn.add_theme_stylebox_override("normal", _make_box(COLOR_PANEL, COLOR_BORDER, 2, 6, 10, 6))
	_pack_btn.add_theme_stylebox_override("hover", _make_box(COLOR_CARD_SELECTED, COLOR_ACCENT, 2, 6, 10, 6))
	_pack_btn.pressed.connect(toggle_inventory)
	add_child(_pack_btn)

	# Floating collection/crafting toast
	_toast_panel = PanelContainer.new()
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_panel.offset_left = -180.0
	_toast_panel.offset_top = -108.0
	_toast_panel.offset_right = 180.0
	_toast_panel.offset_bottom = -72.0
	_toast_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.11, 0.15, 0.92), COLOR_ACCENT, 1, 6, 12, 6))
	_toast_panel.visible = false
	add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_size_override("font_size", 14)
	_toast_label.add_theme_color_override("font_color", COLOR_ACCENT)
	_toast_panel.add_child(_toast_label)

	# Dim background
	_dim_bg = ColorRect.new()
	_dim_bg.color = COLOR_DIM
	_dim_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim_bg.gui_input.connect(_on_dim_clicked)
	add_child(_dim_bg)

	# Main centered panel
	_center = CenterContainer.new()
	_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(650, 460)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", _make_box(COLOR_PANEL, COLOR_BORDER, 2, 10, 18, 16))
	_center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(vbox)

	# Header + Tabs
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)

	var title := Label.new()
	title.text = "SURVIVAL PACK"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", COLOR_TEXT)
	header.add_child(title)

	_inv_tab_btn = _make_tab_btn("INVENTORY", func() -> void: _switch_tab(ActiveTab.INVENTORY))
	header.add_child(_inv_tab_btn)

	_craft_tab_btn = _make_tab_btn("CRAFTING", func() -> void: _switch_tab(ActiveTab.CRAFTING))
	header.add_child(_craft_tab_btn)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(34, 32)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_stylebox_override("normal", _make_box(COLOR_CARD, COLOR_BORDER, 1, 6, 8, 4))
	close_btn.pressed.connect(close_inventory)
	header.add_child(close_btn)

	# --- INVENTORY TAB ---
	_inv_scroll = ScrollContainer.new()
	_inv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(_inv_scroll)

	var inv_vbox := VBoxContainer.new()
	inv_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_vbox.add_theme_constant_override("separation", 10)
	_inv_scroll.add_child(inv_vbox)

	var core_title := Label.new()
	core_title.text = "CORE RESOURCES"
	core_title.add_theme_font_size_override("font_size", 12)
	core_title.add_theme_color_override("font_color", COLOR_ACCENT)
	inv_vbox.add_child(core_title)

	_core_grid = GridContainer.new()
	_core_grid.columns = 4
	_core_grid.add_theme_constant_override("h_separation", 10)
	_core_grid.add_theme_constant_override("v_separation", 10)
	inv_vbox.add_child(_core_grid)

	_empty_banner = PanelContainer.new()
	_empty_banner.add_theme_stylebox_override("panel", _make_box(COLOR_CARD_EMPTY, COLOR_BORDER, 1, 6, 12, 10))
	inv_vbox.add_child(_empty_banner)

	var empty_lbl := Label.new()
	empty_lbl.text = "Your pack is empty. Explore the ruins to collect Wood, Stone, Herbs, and Scrap."
	empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_lbl.add_theme_font_size_override("font_size", 13)
	empty_lbl.add_theme_color_override("font_color", COLOR_MUTED)
	_empty_banner.add_child(empty_lbl)

	_extra_label = Label.new()
	_extra_label.text = "CRAFTED ITEMS & SUPPLIES"
	_extra_label.add_theme_font_size_override("font_size", 12)
	_extra_label.add_theme_color_override("font_color", COLOR_ACCENT)
	_extra_label.visible = false
	inv_vbox.add_child(_extra_label)

	_extra_grid = GridContainer.new()
	_extra_grid.columns = 4
	_extra_grid.add_theme_constant_override("h_separation", 10)
	_extra_grid.add_theme_constant_override("v_separation", 10)
	_extra_grid.visible = false
	inv_vbox.add_child(_extra_grid)

	# --- CRAFTING TAB ---
	_craft_scroll = ScrollContainer.new()
	_craft_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_craft_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_craft_scroll.visible = false
	vbox.add_child(_craft_scroll)

	_craft_list = VBoxContainer.new()
	_craft_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_craft_list.add_theme_constant_override("separation", 8)
	_craft_scroll.add_child(_craft_list)

	# --- ITEM INSPECTOR FOOTER ---
	var insp_box := PanelContainer.new()
	insp_box.add_theme_stylebox_override("panel", _make_box(COLOR_CARD, COLOR_BORDER, 1, 8, 12, 10))
	vbox.add_child(insp_box)

	var insp_hbox := HBoxContainer.new()
	insp_hbox.add_theme_constant_override("separation", 12)
	insp_box.add_child(insp_hbox)

	_insp_icon = TextureRect.new()
	_insp_icon.custom_minimum_size = Vector2(40, 40)
	_insp_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_insp_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_insp_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	insp_hbox.add_child(_insp_icon)

	var insp_text := VBoxContainer.new()
	insp_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	insp_hbox.add_child(insp_text)

	var insp_top := HBoxContainer.new()
	insp_text.add_child(insp_top)

	_insp_title = Label.new()
	_insp_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_insp_title.add_theme_font_size_override("font_size", 15)
	_insp_title.add_theme_color_override("font_color", COLOR_TEXT)
	insp_top.add_child(_insp_title)

	_insp_qty = Label.new()
	_insp_qty.add_theme_font_size_override("font_size", 14)
	_insp_qty.add_theme_color_override("font_color", COLOR_ACCENT)
	insp_top.add_child(_insp_qty)

	_insp_desc = Label.new()
	_insp_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insp_desc.add_theme_font_size_override("font_size", 12)
	_insp_desc.add_theme_color_override("font_color", COLOR_MUTED)
	insp_text.add_child(_insp_desc)

	_use_btn = Button.new()
	_use_btn.text = "USE"
	_use_btn.custom_minimum_size = Vector2(72, 36)
	_use_btn.focus_mode = Control.FOCUS_NONE
	_use_btn.add_theme_stylebox_override("normal", _make_box(Color(0.14, 0.34, 0.32, 1.0), COLOR_ACCENT, 1, 6, 10, 6))
	_use_btn.pressed.connect(_on_use_pressed)
	_use_btn.visible = false
	insp_hbox.add_child(_use_btn)

	_status_label = Label.new()
	_status_label.text = "Press [I] or [ESC] to close"
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", COLOR_MUTED)
	vbox.add_child(_status_label)

	_update_tab_styles()


func _make_tab_btn(text_val: String, cb: Callable) -> Button:
	var btn := Button.new()
	btn.text = text_val
	btn.custom_minimum_size = Vector2(100, 32)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 13)
	btn.pressed.connect(cb)
	return btn


func _switch_tab(tab: ActiveTab) -> void:
	_active_tab = tab
	_inv_scroll.visible = (_active_tab == ActiveTab.INVENTORY)
	_craft_scroll.visible = (_active_tab == ActiveTab.CRAFTING)
	_update_tab_styles()


func _update_tab_styles() -> void:
	var inv_on := (_active_tab == ActiveTab.INVENTORY)
	_inv_tab_btn.add_theme_color_override("font_color", COLOR_ACCENT if inv_on else COLOR_MUTED)
	_inv_tab_btn.add_theme_stylebox_override("normal", _make_box(COLOR_CARD_SELECTED if inv_on else COLOR_CARD, COLOR_ACCENT if inv_on else COLOR_BORDER, 2 if inv_on else 1, 6, 10, 4))

	var craft_on := (_active_tab == ActiveTab.CRAFTING)
	_craft_tab_btn.add_theme_color_override("font_color", COLOR_ACCENT if craft_on else COLOR_MUTED)
	_craft_tab_btn.add_theme_stylebox_override("normal", _make_box(COLOR_CARD_SELECTED if craft_on else COLOR_CARD, COLOR_ACCENT if craft_on else COLOR_BORDER, 2 if craft_on else 1, 6, 10, 4))


func _refresh_ui() -> void:
	for child in _core_grid.get_children():
		child.queue_free()
	for child in _extra_grid.get_children():
		child.queue_free()

	var inv: Dictionary = InventoryManager.get_inventory()
	var total: int = 0
	for qty in inv.values():
		total += int(qty)

	_pack_btn.text = "PACK (%d) [I]" % total if total > 0 else "PACK [I]"
	_empty_banner.visible = (total == 0)

	for item_id in ItemDatabase.CORE_RESOURCES:
		_core_grid.add_child(_create_slot(item_id, InventoryManager.get_item_count(item_id)))

	var has_extra := false
	for key in inv.keys():
		var item_id := StringName(key)
		if not ItemDatabase.CORE_RESOURCES.has(item_id) and int(inv[key]) > 0:
			has_extra = true
			_extra_grid.add_child(_create_slot(item_id, int(inv[key])))

	_extra_label.visible = has_extra
	_extra_grid.visible = has_extra
	_refresh_crafting()
	_refresh_inspector()


func _create_slot(item_id: StringName, count: int) -> Button:
	var selected := (_selected_id == item_id)
	var owned := (count > 0)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(132, 86)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	var bg := COLOR_CARD_SELECTED if selected else (COLOR_CARD if owned else COLOR_CARD_EMPTY)
	btn.add_theme_stylebox_override("normal", _make_box(bg, COLOR_ACCENT if selected else COLOR_BORDER, 2 if selected else 1, 8, 8, 8))
	btn.add_theme_stylebox_override("hover", _make_box(COLOR_CARD_SELECTED, COLOR_ACCENT, 2, 8, 8, 8))
	btn.pressed.connect(func() -> void:
		_selected_id = item_id
		_refresh_ui()
	)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn.add_child(vbox)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	vbox.add_child(row)

	var icon := TextureRect.new()
	icon.texture = ItemDatabase.get_icon(item_id)
	icon.custom_minimum_size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.modulate = Color.WHITE if owned else Color(0.55, 0.60, 0.65, 0.5)
	row.add_child(icon)

	var qty := Label.new()
	qty.text = "x%d" % count
	qty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qty.add_theme_font_size_override("font_size", 18)
	qty.add_theme_color_override("font_color", COLOR_ACCENT if owned else COLOR_MUTED)
	row.add_child(qty)

	var lbl := Label.new()
	lbl.text = ItemDatabase.get_display_name(item_id)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", COLOR_TEXT if owned else COLOR_MUTED)
	vbox.add_child(lbl)

	return btn


func _refresh_crafting() -> void:
	for child in _craft_list.get_children():
		child.queue_free()

	for recipe in CraftingRecipes.get_recipes():
		var out_id: StringName = recipe.get("output_id", &"")
		var can_make: bool = CraftingRecipes.can_craft(recipe)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(COLOR_CARD if can_make else COLOR_CARD_EMPTY, COLOR_ACCENT if can_make else COLOR_BORDER, 1, 8, 12, 8))
		_craft_list.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		card.add_child(hbox)

		var icon := TextureRect.new()
		icon.texture = ItemDatabase.get_icon(out_id)
		icon.custom_minimum_size = Vector2(36, 36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hbox.add_child(icon)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(info)

		var name_lbl := Label.new()
		name_lbl.text = "%s (Owned: %d)" % [ItemDatabase.get_display_name(out_id), InventoryManager.get_item_count(out_id)]
		name_lbl.add_theme_font_size_override("font_size", 14)
		name_lbl.add_theme_color_override("font_color", COLOR_TEXT)
		info.add_child(name_lbl)

		var req_row := HBoxContainer.new()
		req_row.add_theme_constant_override("separation", 10)
		info.add_child(req_row)

		var ingredients: Dictionary = recipe.get("ingredients", {})
		for ing_id in ingredients.keys():
			var need: int = int(ingredients[ing_id])
			var have: int = InventoryManager.get_item_count(ing_id)
			var req_lbl := Label.new()
			req_lbl.text = "%s %d/%d" % [ItemDatabase.get_display_name(ing_id), have, need]
			req_lbl.add_theme_font_size_override("font_size", 11)
			req_lbl.add_theme_color_override("font_color", COLOR_ACCENT if have >= need else COLOR_WARN)
			req_row.add_child(req_lbl)

		var craft_btn := Button.new()
		craft_btn.text = "CRAFT"
		craft_btn.custom_minimum_size = Vector2(78, 34)
		craft_btn.focus_mode = Control.FOCUS_NONE
		craft_btn.add_theme_stylebox_override("normal", _make_box(Color(0.14, 0.34, 0.32, 1.0) if can_make else COLOR_CARD_EMPTY, COLOR_ACCENT if can_make else COLOR_BORDER, 1, 6, 8, 6))
		craft_btn.pressed.connect(func() -> void: _on_craft_pressed(recipe))
		hbox.add_child(craft_btn)


func _on_craft_pressed(recipe: Dictionary) -> void:
	var result: Dictionary = CraftingRecipes.craft(recipe)
	var ok: bool = bool(result.get("ok", false))
	var msg: String = str(result.get("message", ""))
	_set_status(msg, not ok)
	if ok:
		_selected_id = recipe.get("output_id", _selected_id)
		show_toast(msg)
	_refresh_ui()


func _on_use_pressed() -> void:
	if not ItemDatabase.is_usable(_selected_id) or not InventoryManager.has_item(_selected_id, 1):
		return
	var heal_amt: float = ItemDatabase.get_heal_amount(_selected_id)
	if heal_amt > 0.0:
		if player_ref == null or not player_ref.has_method("heal"):
			return
		if not bool(player_ref.call("heal", heal_amt)):
			_set_status("Arin is already at full health.", true)
			return
	InventoryManager.remove_item(_selected_id, 1)
	var msg := "Used %s (+%d HP)" % [ItemDatabase.get_display_name(_selected_id), roundi(heal_amt)]
	_set_status(msg, false)
	show_toast(msg)
	_refresh_ui()


func _refresh_inspector() -> void:
	var count: int = InventoryManager.get_item_count(_selected_id)
	_insp_icon.texture = ItemDatabase.get_icon(_selected_id)
	_insp_title.text = ItemDatabase.get_display_name(_selected_id)
	_insp_qty.text = "Owned: %d" % count
	_insp_desc.text = ItemDatabase.get_description(_selected_id)
	_use_btn.visible = (count > 0 and ItemDatabase.is_usable(_selected_id))


func _set_status(msg: String, is_warn: bool) -> void:
	_status_label.text = msg
	_status_label.add_theme_color_override("font_color", COLOR_WARN if is_warn else COLOR_ACCENT)


func _on_item_added(item_id: StringName, amount: int, total: int) -> void:
	_refresh_ui()
	if not _is_open:
		show_toast("+%d %s (Total: %d)" % [amount, ItemDatabase.get_display_name(item_id), total])


func _on_item_removed(_item_id: StringName, _amount: int, _total: int) -> void:
	_refresh_ui()


func show_toast(message: String) -> void:
	_toast_label.text = message
	_toast_panel.visible = true
	_toast_panel.modulate.a = 0.0
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, 0.15)
	_toast_tween.tween_interval(1.8)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func() -> void: _toast_panel.visible = false)


func _on_dim_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close_inventory()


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