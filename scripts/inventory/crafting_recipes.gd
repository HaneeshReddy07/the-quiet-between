extends RefCounted
class_name CraftingRecipes


static func get_recipes() -> Array[Dictionary]:
	return [
		{
			"output_id": &"healing_potion",
			"output_amount": 1,
			"ingredients": {&"herbs": 2, &"wood": 1},
		},
		{
			"output_id": &"wooden_torch",
			"output_amount": 1,
			"ingredients": {&"wood": 2, &"scrap": 1},
		},
		{
			"output_id": &"repair_kit",
			"output_amount": 1,
			"ingredients": {&"wood": 1, &"stone": 1, &"scrap": 1},
		},
		{
			"output_id": &"sound_amplifier",
			"output_amount": 1,
			"ingredients": {&"scrap": 2, &"stone": 2},
		},
		{
			"output_id": &"protective_gear",
			"output_amount": 1,
			"ingredients": {&"wood": 2, &"stone": 2, &"scrap": 2},
		},
	]


static func can_craft(recipe: Dictionary) -> bool:
	var ingredients: Dictionary = recipe.get("ingredients", {})
	for item_id in ingredients.keys():
		if not InventoryManager.has_item(item_id, int(ingredients[item_id])):
			return false
	return true


static func get_missing_summary(recipe: Dictionary) -> String:
	var missing: PackedStringArray = []
	var ingredients: Dictionary = recipe.get("ingredients", {})
	for item_id in ingredients.keys():
		var need: int = int(ingredients[item_id])
		var have: int = InventoryManager.get_item_count(item_id)
		if have < need:
			missing.append("%d %s" % [need - have, ItemDatabase.get_display_name(item_id)])
	return ", ".join(missing)


static func craft(recipe: Dictionary) -> Dictionary:
	if not can_craft(recipe):
		return {
			"ok": false,
			"message": "Not enough resources — need %s." % get_missing_summary(recipe),
		}

	var ingredients: Dictionary = recipe.get("ingredients", {})
	for item_id in ingredients.keys():
		if not InventoryManager.remove_item(item_id, int(ingredients[item_id])):
			return {"ok": false, "message": "Could not consume resources."}

	var output_id: StringName = recipe.get("output_id", &"")
	var output_amount: int = int(recipe.get("output_amount", 1))
	InventoryManager.add_item(output_id, output_amount)

	return {
		"ok": true,
		"message": "Crafted %s x%d!" % [ItemDatabase.get_display_name(output_id), output_amount],
	}
