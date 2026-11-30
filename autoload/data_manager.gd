extends Node

## Data Manager
## Autoload singleton for loading and managing game data

signal data_loaded
signal data_load_failed(error: String)

var creature_data: Dictionary = {}
var ability_data: Dictionary = {}
var region_data: Dictionary = {}
var item_data: Dictionary = {}

var is_loaded: bool = false

func _ready() -> void:
	print("DataManager: Initializing...")
	load_all_data()

## Load all game data files
func load_all_data() -> void:
	print("DataManager: Loading game data...")
	is_loaded = false

	var error_occurred := false
	var error_message := ""

	# Load creature data
	if not load_creature_data():
		error_occurred = true
		error_message = "Failed to load creature data"

	# Load ability data
	if not load_ability_data():
		error_occurred = true
		error_message = "Failed to load ability data"

	# Load region data
	if not load_region_data():
		error_occurred = true
		error_message = "Failed to load region data"

	# Load item data
	if not load_item_data():
		error_occurred = true
		error_message = "Failed to load item data"

	if error_occurred:
		print("DataManager: ERROR - ", error_message)
		emit_signal("data_load_failed", error_message)
	else:
		is_loaded = true
		print("DataManager: All data loaded successfully")
		print("  - Creatures: ", creature_data.size())
		print("  - Abilities: ", ability_data.size())
		print("  - Regions: ", region_data.size())
		print("  - Items: ", item_data.size())
		emit_signal("data_loaded")

## Load creature species data from JSON files
func load_creature_data() -> bool:
	var result: Dictionary = _load_data_directory("res://data/creatures/", "species_id", "creature")
	creature_data = result["data"]
	return result["success"]

## Load ability data from JSON files
func load_ability_data() -> bool:
	var result: Dictionary = _load_data_directory("res://data/abilities/", "ability_id", "ability")
	ability_data = result["data"]
	return result["success"]

## Load region data from JSON files
func load_region_data() -> bool:
	var result: Dictionary = _load_data_directory("res://data/regions/", "region_id", "region")
	region_data = result["data"]
	return result["success"]

## Load item data from JSON files
func load_item_data() -> bool:
	var result: Dictionary = _load_data_directory("res://data/items/", "item_id", "item")
	item_data = result["data"]
	return result["success"]

func _load_data_directory(path: String, id_field: String, category: String) -> Dictionary:
	var loaded_data: Dictionary = {}
	var dir := DirAccess.open(path)
	if dir == null:
		print("DataManager: Failed to open ", category, " directory: ", path)
		return {"success": false, "data": loaded_data}

	var has_errors := false
	var json_file_count := 0
	dir.list_dir_begin()
	var file_name := dir.get_next()

	while file_name != "":
		if file_name.ends_with(".json"):
			json_file_count += 1
			var file_path: String = path + file_name
			var json := JSON.new()
			var parse_result: Error = json.parse(FileAccess.get_file_as_string(file_path))

			if parse_result != OK:
				print("DataManager: ERROR - Failed to parse ", file_path, ": ", json.get_error_message())
				has_errors = true
			elif typeof(json.data) != TYPE_DICTIONARY:
				print("DataManager: ERROR - Expected a JSON object in ", file_path)
				has_errors = true
			else:
				var data: Dictionary = json.data
				var item_id: Variant = data.get(id_field, "")
				if typeof(item_id) != TYPE_STRING or item_id.is_empty():
					print("DataManager: ERROR - ", file_path, " is missing a valid ", id_field)
					has_errors = true
				elif loaded_data.has(item_id):
					print("DataManager: ERROR - Duplicate ", id_field, " '", item_id, "' in ", file_path)
					has_errors = true
				else:
					loaded_data[item_id] = data
					print("DataManager: Loaded ", category, ": ", item_id)

		file_name = dir.get_next()

	dir.list_dir_end()
	if json_file_count == 0:
		print("DataManager: ERROR - No JSON files found in ", path)
		has_errors = true

	return {"success": not has_errors and not loaded_data.is_empty(), "data": loaded_data}

## Get creature data by species ID
func get_creature(species_id: String) -> Dictionary:
	if creature_data.has(species_id):
		# Return a deep copy to prevent modification of original data
		return creature_data[species_id].duplicate(true)
	else:
		print("DataManager: WARNING - Creature not found: ", species_id)
		return {}

## Get ability data by ability ID
func get_ability(ability_id: String) -> Dictionary:
	if ability_data.has(ability_id):
		# Return a deep copy to prevent modification of original data
		return ability_data[ability_id].duplicate(true)
	else:
		print("DataManager: WARNING - Ability not found: ", ability_id)
		return {}

## Get region data by region ID
func get_region(region_id: String) -> Dictionary:
	if region_data.has(region_id):
		return region_data[region_id].duplicate(true)
	else:
		print("DataManager: WARNING - Region not found: ", region_id)
		return {}

## Get item data by item ID
func get_item(item_id: String) -> Dictionary:
	if item_data.has(item_id):
		return item_data[item_id].duplicate(true)
	else:
		print("DataManager: WARNING - Item not found: ", item_id)
		return {}

## Get all creature IDs
func get_all_creature_ids() -> Array:
	return creature_data.keys()

## Get all ability IDs
func get_all_ability_ids() -> Array:
	return ability_data.keys()

## Get all region IDs
func get_all_region_ids() -> Array:
	return region_data.keys()

## Get all item IDs
func get_all_item_ids() -> Array:
	return item_data.keys()
