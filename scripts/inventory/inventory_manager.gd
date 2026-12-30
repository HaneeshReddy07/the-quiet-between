extends Node

signal item_added(item_id: StringName, amount: int, total: int)
signal item_removed(item_id: StringName, amount: int, total: int)

var items: Dictionary = {}

func add_item(item_id: StringName, amount: int = 1) -> bool:
	if item_id == &"" or amount <= 0:
		return false

	var current_amount: int = int(items.get(item_id, 0))
	var new_amount: int = current_amount + amount

	items[item_id] = new_amount

	item_added.emit(item_id, amount, new_amount)

	print("Inventory: ", item_id, " x", new_amount)

	return true

func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if amount <= 0:
		return false

	var current_amount: int = int(items.get(item_id, 0))

	if current_amount < amount:
		return false

	var new_amount: int = current_amount - amount

	if new_amount == 0:
		items.erase(item_id)
	else:
		items[item_id] = new_amount

	item_removed.emit(item_id, amount, new_amount)

	return true

func has_item(item_id: StringName, amount: int = 1) -> bool:
	return int(items.get(item_id, 0)) >= amount

func get_item_count(item_id: StringName) -> int:
	return int(items.get(item_id, 0))

func get_inventory() -> Dictionary:
	return items.duplicate()
