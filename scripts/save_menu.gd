extends Control

## Save Menu UI
## Allows player to save game to different slots

@onready var title = $Panel/Title
@onready var save_slot1 = $Panel/SaveSlot1
@onready var save_slot2 = $Panel/SaveSlot2
@onready var save_slot3 = $Panel/SaveSlot3
@onready var cancel = $Panel/Cancel

func _ready():
	visible = false
	
	save_slot1.pressed.connect(_on_save_slot1)
	save_slot2.pressed.connect(_on_save_slot2)
	save_slot3.pressed.connect(_on_save_slot3)
	cancel.pressed.connect(_on_cancel)
	
	_update_slot_labels()

func _update_slot_labels():
	for i in range(3):
		var info = SaveManager.get_save_info(i)
		var button = get_node("Panel/SaveSlot" + str(i + 1))
		
		if info.is_empty():
			button.text = "Slot " + str(i + 1) + " (Empty)"
		else:
			button.text = "Slot " + str(i + 1) + "\n" + info.timestamp + "\nParty: " + str(info.party_size)

func show_menu():
	visible = true
	_update_slot_labels()

func hide_menu():
	visible = false

func _on_save_slot1():
	_save_to_slot(0)

func _on_save_slot2():
	_save_to_slot(1)

func _on_save_slot3():
	_save_to_slot(2)

func _save_to_slot(slot: int):
	if SaveManager.save_game(slot):
		print("SaveMenu: Saved to slot ", slot)
		hide_menu()
	else:
		print("SaveMenu: Failed to save to slot ", slot)

func _on_cancel():
	hide_menu()
