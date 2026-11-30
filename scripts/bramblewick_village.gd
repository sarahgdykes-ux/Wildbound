extends Node2D

## Bramblewick Village scene
## Starting settlement and hub for the player

@onready var dialogue_box = $DialogueLayer/DialogueRoot/DialogueBox
@onready var village_guide = $VillageGuide
@onready var objective_label: Label = $QuestHUD/ObjectivePanel/ObjectiveLabel

func _ready():
	print("BramblewickVillage: Village loaded")

	# Connect to woods exit
	$WoodsExit.body_entered.connect(_on_woods_exit_entered)
	
	# Connect to village exit
	$VillageExit.body_entered.connect(_on_village_exit_entered)

	# Connect to dialogue box
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)

	# Set up village guide dialogue
	village_guide.dialogue_started.connect(_on_guide_dialogue)

	# Set up doors
	for door in $Doors.get_children():
		door.door_opened.connect(_on_door_opened)
		door.door_closed.connect(_on_door_closed)

	# Set up items
	for item in $Items.get_children():
		item.item_collected.connect(_on_item_collected)
		# Set item IDs based on node name
		if item.name == "ForestBerries":
			item.item_id = "forest_berries"
			item.item_name = "Forest Berries"
		elif item.name == "GoldCoin":
			item.item_id = "gold_coin"
			item.item_name = "Gold Coin"

func _on_woods_exit_entered(body: Node2D):
	if body.is_in_group("player"):
		print("BramblewickVillage: Player exiting to Whispering Woods")
		# TODO: Save player position
		# TODO: Transition to Whispering Woods
		get_tree().call_deferred("change_scene_to_file", "res://scenes/whispering_woods.tscn")

func _on_village_exit_entered(body: Node2D):
	if body.is_in_group("player"):
		print("BramblewickVillage: Player at village exit (placeholder)")
		# TODO: Future expansion area

func _on_guide_dialogue():
	objective_label.text = "OBJECTIVE\nFind a Mosskit in the Whispering Woods."
	var dialogue_lines = [
		"Welcome to Bramblewick Village, traveler!",
		"Mosskits have been seen in the Whispering Woods to the east.",
		"Head there and find one. Come back and tell me what you discover."
	]
	dialogue_box.start_dialogue("Village Guide", dialogue_lines)

func _on_dialogue_finished():
	print("BramblewickVillage: Dialogue finished")

func _on_door_opened(building_name: String):
	print("BramblewickVillage: Player opened ", building_name)
	if building_name == "Sanctuary":
		get_tree().change_scene_to_file("res://scenes/sanctuary.tscn")
	# TODO: Enter other buildings

func _on_door_closed(building_name: String):
	print("BramblewickVillage: Player closed ", building_name)

func _on_item_collected(item_id: String):
	print("BramblewickVillage: Player collected item: ", item_id)
	# TODO: Add to inventory
