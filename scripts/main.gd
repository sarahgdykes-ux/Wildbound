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

	# Load Bramblewick Village (deferred to avoid scene tree conflicts)
	call_deferred("_load_village_scene")

func _load_village_scene():
	get_tree().change_scene_to_file("res://scenes/bramblewick_village.tscn")

func _on_data_load_failed(error: String):
	print("Main: ERROR - Failed to load data: ", error)
