extends Control

## Inventory UI
## Displays player's collected items

@onready var title = $Panel/Title
@onready var item_list = $Panel/ItemList
@onready var close = $Panel/Close

func _ready():
	visible = false
	close.pressed.connect(_on_close)
	InventoryManager.item_added.connect(_on_item_added)
	InventoryManager.item_removed.connect(_on_item_removed)

func show_inventory():
	visible = true
	_update_inventory("")

func hide_inventory():
	visible = false

func _update_inventory(_item_id: String = ""):
	var inventory = InventoryManager.get_inventory()
	
	if inventory.is_empty():
		item_list.text = "Inventory is empty"
		return
	
	var text = ""
	for item_id in inventory:
		var quantity = inventory[item_id]
		var item_data = DataManager.get_item(item_id)
		var item_name = item_data.get("name", item_id)
		text += item_name + " x" + str(quantity) + "\n"
	
	item_list.text = text.strip_edges()

func _on_close():
	hide_inventory()

func _on_item_added(_item_id: String):
	_update_inventory(_item_id)

func _on_item_removed(_item_id: String):
	_update_inventory(_item_id)
