extends RefCounted
class_name ItemDatabase

const CORE_RESOURCES: Array[StringName] = [
	&"wood",
	&"stone",
	&"herbs",
	&"scrap",
]

const ITEMS: Dictionary = {
	&"wood": {
		"name": "Weathered Wood",
		"description": "Dry timber salvaged from collapsed ruins. Used for torches and tools.",
		"color": Color(0.68, 0.45, 0.25, 1.0),
		"usable": false,
	},
	&"stone": {
		"name": "Ruin Stone",
		"description": "Chipped masonry from the Forgotten City. Used to reinforce gear.",
		"color": Color(0.62, 0.68, 0.74, 1.0),
		"usable": false,
	},
	&"herbs": {
		"name": "Silence Herbs",
		"description": "Pale glowing leaves found in quiet corners. Brewed into healing tonics.",
		"color": Color(0.32, 0.82, 0.58, 1.0),
		"usable": false,
	},
	&"scrap": {
		"name": "Radio Scrap",
		"description": "Salvaged coils and metal parts from old receivers and relays.",
		"color": Color(0.74, 0.58, 0.42, 1.0),
		"usable": false,
	},
	&"healing_potion": {
		"name": "Healing Tonic",
		"description": "Restores 45 HP immediately when used from your pack.",
		"color": Color(0.90, 0.30, 0.38, 1.0),
		"usable": true,
		"heal_amount": 45.0,
	},
	&"wooden_torch": {
		"name": "Wooden Torch",
		"description": "Casts warm light through dark passages in the ruins.",
		"color": Color(0.96, 0.66, 0.26, 1.0),
		"usable": false,
	},
	&"repair_kit": {
		"name": "Field Repair Kit",
		"description": "Salvaged patches and fasteners. Restores 25 HP when used.",
		"color": Color(0.68, 0.54, 0.40, 1.0),
		"usable": true,
		"heal_amount": 25.0,
	},
	&"sound_amplifier": {
		"name": "Sound Amplifier",
		"description": "Passive gear: Boosts Arin's attack damage by +10 while carried.",
		"color": Color(0.36, 0.80, 0.92, 1.0),
		"usable": false,
	},
	&"protective_gear": {
		"name": "Acoustic Vest",
		"description": "Passive gear: Reduces incoming sonic damage by 20% while carried.",
		"color": Color(0.48, 0.78, 0.76, 1.0),
		"usable": false,
	},
}

static var _icon_cache: Dictionary = {}


static func get_item(item_id: StringName) -> Dictionary:
	if ITEMS.has(item_id):
		return ITEMS[item_id]
	return {
		"name": String(item_id).capitalize(),
		"description": "A salvaged item found in MURMURWAKE.",
		"color": Color(0.78, 0.84, 0.88, 1.0),
		"usable": false,
	}


static func get_display_name(item_id: StringName) -> String:
	return str(get_item(item_id).get("name", String(item_id).capitalize()))


static func get_description(item_id: StringName) -> String:
	return str(get_item(item_id).get("description", ""))


static func get_color(item_id: StringName) -> Color:
	return get_item(item_id).get("color", Color(0.78, 0.84, 0.88, 1.0))


static func is_usable(item_id: StringName) -> bool:
	return bool(get_item(item_id).get("usable", false))


static func get_heal_amount(item_id: StringName) -> float:
	return float(get_item(item_id).get("heal_amount", 0.0))


static func get_icon(item_id: StringName) -> Texture2D:
	if _icon_cache.has(item_id):
		return _icon_cache[item_id]

	var base_color: Color = get_color(item_id)
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	for y in range(2, 14):
		for x in range(2, 14):
			if x == 2 or x == 13 or y == 2 or y == 13:
				img.set_pixel(x, y, Color(0.08, 0.11, 0.15, 1.0))
			elif x <= 5 and y <= 5:
				img.set_pixel(x, y, base_color.lightened(0.28))
			elif x >= 10 or y >= 10:
				img.set_pixel(x, y, base_color.darkened(0.25))
			else:
				img.set_pixel(x, y, base_color)

	var tex := ImageTexture.create_from_image(img)
	_icon_cache[item_id] = tex
	return tex
