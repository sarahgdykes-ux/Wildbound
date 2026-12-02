extends Control

## Starter Selection UI
## Allows player to choose their first creature

@onready var mosskit_button = $MosskitOption/MosskitPanel/MosskitButton
@onready var cindlet_button = $CindletOption/CindletPanel/CindletButton
@onready var ripplet_button = $RippletOption/RippletPanel/RippletButton

func _ready():
	mosskit_button.pressed.connect(_on_mosskit_chosen)
	cindlet_button.pressed.connect(_on_cindlet_chosen)
	ripplet_button.pressed.connect(_on_ripplet_chosen)

func _on_mosskit_chosen():
	_create_starter("mosskit")

func _on_cindlet_chosen():
	_create_starter("cindlet")

func _on_ripplet_chosen():
	_create_starter("ripplet")

func _create_starter(species_id: String):
	var species_data = DataManager.get_creature(species_id)
	if species_data.is_empty():
		print("StarterSelection: ERROR - Species not found: ", species_id)
		return

	var starter = CreatureInstance.new()
	starter.initialize(species_data)
	starter.known_abilities = species_data.get("abilities", []).duplicate()
	starter.creature_id = species_id + "_starter_0001"
	starter.level = 5  # Start at level 5 for better early game experience

	PartyManager.add_creature(starter)
	print("StarterSelection: Created starter ", species_id)

	# Save the game
	SaveManager.save_game(0)

	# Transition to village
	get_tree().change_scene_to_file("res://scenes/bramblewick_village.tscn")
