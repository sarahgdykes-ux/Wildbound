extends Node

## Main game entry point
## This scene is loaded first and handles game initialization

func _ready():
	print("Wildbound: Echoes of the Forgotten")
	print("Initializing game...")

	# Wait for data to load
	DataManager.data_loaded.connect(_on_data_loaded)
	DataManager.data_load_failed.connect(_on_data_load_failed)

	if DataManager.is_loaded:
		_on_data_loaded()
	else:
		print("Main: Waiting for data to load...")

func _on_data_loaded():
	print("Main: Data loaded successfully!")
	print("  Creatures available: ", DataManager.get_all_creature_ids())
	print("  Abilities available: ", DataManager.get_all_ability_ids())
	print("  Regions available: ", DataManager.get_all_region_ids())

	# Check for auto-save
	if SaveManager.save_exists(0):
		print("Main: Save file found, loading...")
		SaveManager.load_game(0)
	else:
		print("Main: No save file, starting new game...")
		_start_new_game()

func _start_new_game():
	# Show starter selection screen
	print("Main: Showing starter selection...")
	get_tree().change_scene_to_file("res://scenes/starter_selection.tscn")

func _on_data_load_failed(error: String):
	print("Main: ERROR - Failed to load data: ", error)
	_start_new_game()
