extends Node

## Inventory Manager
## Autoload singleton for managing player inventory

signal item_added(item_id: String)
signal item_removed(item_id: String)
signal item_used(item_id: String)

var inventory: Dictionary = {}  # {item_id: quantity}
var max_stack_size: int = 99

func _ready() -> void:
	print("InventoryManager: Initialized")

## Add item to inventory
func add_item(item_id: String, quantity: int = 1) -> bool:
	if quantity <= 0:
		print("InventoryManager: Invalid quantity")
		return false
	
	if inventory.has(item_id):
		var current = inventory[item_id]
		var new_quantity = current + quantity
		if new_quantity > max_stack_size:
			inventory[item_id] = max_stack_size
			print("InventoryManager: Stack reached max for ", item_id)
		else:
			inventory[item_id] = new_quantity
	else:
		inventory[item_id] = quantity
	
	print("InventoryManager: Added ", quantity, " of ", item_id)
	emit_signal("item_added", item_id)
	return true

## Remove item from inventory
func remove_item(item_id: String, quantity: int = 1) -> bool:
	if not inventory.has(item_id):
		print("InventoryManager: Item not in inventory: ", item_id)
		return false
	
	var current = inventory[item_id]
	if current < quantity:
		print("InventoryManager: Not enough of ", item_id)
		return false
	
	var new_quantity = current - quantity
	if new_quantity <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = new_quantity
	
	print("InventoryManager: Removed ", quantity, " of ", item_id)
	emit_signal("item_removed", item_id)
	return true

## Get item quantity
func get_quantity(item_id: String) -> int:
	return inventory.get(item_id, 0)

## Check if player has item
func has_item(item_id: String) -> bool:
	return inventory.has(item_id) and inventory[item_id] > 0

## Check if player has at least X of an item
func has_quantity(item_id: String, required: int) -> bool:
	return get_quantity(item_id) >= required

## Use item
func use_item(item_id: String) -> bool:
	if not has_item(item_id):
		print("InventoryManager: Cannot use item - not in inventory")
		return false
	
	var item_data = DataManager.get_item(item_id)
	if item_data.is_empty():
		print("InventoryManager: Unknown item: ", item_id)
		return false
	
	# Handle different item types
	match item_data.type:
		"consumable":
			# Remove item after use
			remove_item(item_id, 1)
			print("InventoryManager: Used consumable ", item_id)
			emit_signal("item_used", item_id)
			return true
		"key_item":
			# Key items are not consumed
			print("InventoryManager: Used key item ", item_id)
			emit_signal("item_used", item_id)
			return true
		"taming":
			# Taming items are consumed
			remove_item(item_id, 1)
			print("InventoryManager: Used taming item ", item_id)
			emit_signal("item_used", item_id)
			return true
		_:
			print("InventoryManager: Unknown item type: ", item_data.type)
			return false

## Get all inventory items
func get_inventory() -> Dictionary:
	return inventory

## Get inventory size
func get_inventory_size() -> int:
	return inventory.size()

## Clear inventory
func clear_inventory() -> void:
	inventory.clear()
	print("InventoryManager: Inventory cleared")
