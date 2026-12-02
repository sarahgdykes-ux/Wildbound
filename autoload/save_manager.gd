extends Node

## Save Manager
## Autoload singleton for saving and loading game state

signal game_saved
signal game_loaded
signal save_failed(error: String)
signal load_failed(error: String)

const SAVE_VERSION = 1
const SAVE_DIR = "user://saves/"
const AUTO_SAVE_NAME = "autosave"
const MAX_SAVE_SLOTS = 5

func _ready() -> void:
	print("SaveManager: Initialized")
	_ensure_save_directory()

## Ensure save directory exists
func _ensure_save_directory() -> void:
	var dir = DirAccess.open(SAVE_DIR)
	if dir == null:
		DirAccess.make_dir_absolute(SAVE_DIR)
		print("SaveManager: Created save directory")

## Create save data structure
func _create_save_data() -> Dictionary:
	var save_data = {
		"version": SAVE_VERSION,
		"timestamp": Time.get_datetime_string_from_system(),
		"player": {
			"current_scene": get_tree().current_scene.scene_file_path,
			"position": Vector2.ZERO,  # Will be set by current scene
		},
		"party": _serialize_party(),
		"sanctuary": _serialize_sanctuary(),
		"inventory": InventoryManager.get_inventory(),
		"world_state": {
			"collected_items": [],
			"defeated_creatures": [],
			"opened_doors": [],
		},
		"metadata": {
			"play_time": 0,  # TODO: Track play time
			"party_size": PartyManager.get_party_size(),
			"sanctuary_size": SanctuaryManager.get_sanctuary_size(),
		}
	}
	return save_data

## Serialize party data
func _serialize_party() -> Array:
	var party_data = []
	var party = PartyManager.get_party()
	for creature in party:
		party_data.append(_serialize_creature(creature))
	return party_data

## Serialize sanctuary data
func _serialize_sanctuary() -> Array:
	var sanctuary_data = []
	var sanctuary = SanctuaryManager.get_sanctuary()
	for creature in sanctuary:
		sanctuary_data.append(_serialize_creature(creature))
	return sanctuary_data

## Serialize a single creature
func _serialize_creature(creature: CreatureInstance) -> Dictionary:
	return {
		"creature_id": creature.creature_id,
		"species_id": creature.species_id,
		"level": creature.level,
		"experience": creature.experience,
		"current_hp": creature.current_hp,
		"relationship": creature.relationship,
		"environmental_affinity": creature.environmental_affinity,
		"known_abilities": creature.known_abilities,
		"evolution_state": creature.evolution_state,
		"personality": creature.personality,
	}

## Save game to specific slot
func save_game(slot: int = 0) -> bool:
	var save_file = SAVE_DIR + "save_" + str(slot) + ".json"
	return _save_to_file(save_file)

## Auto-save
func auto_save() -> bool:
	var save_file = SAVE_DIR + AUTO_SAVE_NAME + ".json"
	return _save_to_file(save_file)

## Save to file
func _save_to_file(file_path: String) -> bool:
	var save_data = _create_save_data()
	
	# Get player position from current scene
	var player = get_tree().get_first_node_in_group("player")
	if player:
		save_data.player.position = player.global_position
		save_data.player.current_scene = get_tree().current_scene.scene_file_path
	
	var json_string = JSON.stringify(save_data, "\t")
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	
	if file == null:
		print("SaveManager: ERROR - Failed to open save file: ", file_path)
		emit_signal("save_failed", "Failed to open save file")
		return false
	
	file.store_string(json_string)
	file.close()
	
	print("SaveManager: Game saved to ", file_path)
	emit_signal("game_saved")
	return true

## Load game from specific slot
func load_game(slot: int = 0) -> bool:
	var save_file = SAVE_DIR + "save_" + str(slot) + ".json"
	return _load_from_file(save_file)

## Load auto-save
func load_auto_save() -> bool:
	var save_file = SAVE_DIR + AUTO_SAVE_NAME + ".json"
	return _load_from_file(save_file)

## Load from file
func _load_from_file(file_path: String) -> bool:
	var file = FileAccess.open(file_path, FileAccess.READ)
	
	if file == null:
		print("SaveManager: ERROR - Failed to open save file: ", file_path)
		emit_signal("load_failed", "Save file not found")
		return false
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		print("SaveManager: ERROR - Failed to parse save file")
		emit_signal("load_failed", "Invalid save file format")
		return false
	
	var save_data = json.data
	
	# Validate version
	if save_data.get("version", 0) != SAVE_VERSION:
		print("SaveManager: WARNING - Save version mismatch")
		# Could implement migration logic here
	
	# Restore party
	_deserialize_party(save_data.party)
	
	# Restore sanctuary
	_deserialize_sanctuary(save_data.sanctuary)
	
	# Restore inventory
	_deserialize_inventory(save_data.inventory)
	
	# Restore world state
	_deserialize_world_state(save_data.world_state)
	
	# Load the saved scene
	var scene_path = save_data.player.current_scene
	get_tree().change_scene_to_file(scene_path)
	
	# Note: Player position will be restored by the scene script after loading
	# We need to store the position for the scene to use
	
	print("SaveManager: Game loaded from ", file_path)
	emit_signal("game_loaded")
	return true

## Deserialize party data
func _deserialize_party(party_data: Array) -> void:
	PartyManager.clear_party()
	
	for creature_data in party_data:
		var species_data = DataManager.get_creature(creature_data.species_id)
		if species_data.is_empty():
			print("SaveManager: WARNING - Species not found: ", creature_data.species_id)
			continue
		
		var creature = CreatureInstance.new()
		creature.initialize(species_data)
		creature.creature_id = creature_data.creature_id
		creature.level = creature_data.level
		creature.experience = creature_data.experience
		creature.current_hp = creature_data.current_hp
		creature.relationship = creature_data.relationship
		creature.environmental_affinity = creature_data.environmental_affinity
		creature.known_abilities = creature_data.known_abilities
		creature.evolution_state = creature_data.evolution_state
		creature.personality = creature_data.personality
		
		PartyManager.add_creature(creature)

## Deserialize sanctuary data
func _deserialize_sanctuary(sanctuary_data: Array) -> void:
	# Clear existing sanctuary (but don't transfer to party - that's for clear_party)
	SanctuaryManager.sanctuary.clear()
	
	for creature_data in sanctuary_data:
		var species_data = DataManager.get_creature(creature_data.species_id)
		if species_data.is_empty():
			print("SaveManager: WARNING - Species not found: ", creature_data.species_id)
			continue
		
		var creature = CreatureInstance.new()
		creature.initialize(species_data)
		creature.creature_id = creature_data.creature_id
		creature.level = creature_data.level
		creature.experience = creature_data.experience
		creature.current_hp = creature_data.current_hp
		creature.relationship = creature_data.relationship
		creature.environmental_affinity = creature_data.environmental_affinity
		creature.known_abilities = creature_data.known_abilities
		creature.evolution_state = creature_data.evolution_state
		creature.personality = creature_data.personality
		
		SanctuaryManager.add_creature(creature)

## Deserialize inventory data
func _deserialize_inventory(inventory_data: Dictionary) -> void:
	InventoryManager.clear_inventory()
	
	for item_id in inventory_data:
		var quantity = inventory_data[item_id]
		InventoryManager.add_item(item_id, quantity)

## Deserialize world state
func _deserialize_world_state(_world_state: Dictionary) -> void:
	# TODO: Implement world state restoration
	# This would handle collected items, defeated creatures, opened doors, etc.
	print("SaveManager: World state loaded (TODO: implement restoration)")

## Check if save exists
func save_exists(slot: int = 0) -> bool:
	var save_file = SAVE_DIR + "save_" + str(slot) + ".json"
	return FileAccess.file_exists(save_file)

## Get save slot info
func get_save_info(slot: int = 0) -> Dictionary:
	var save_file = SAVE_DIR + "save_" + str(slot) + ".json"
	
	if not FileAccess.file_exists(save_file):
		return {}
	
	var file = FileAccess.open(save_file, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	json.parse(json_string)
	var save_data = json.data
	
	return {
		"timestamp": save_data.get("timestamp", "Unknown"),
		"party_size": save_data.metadata.get("party_size", 0),
		"sanctuary_size": save_data.metadata.get("sanctuary_size", 0),
		"scene": save_data.player.get("current_scene", "Unknown"),
	}

## Delete save
func delete_save(slot: int = 0) -> bool:
	var save_file = SAVE_DIR + "save_" + str(slot) + ".json"
	
	if not FileAccess.file_exists(save_file):
		return false
	
	DirAccess.remove_absolute(save_file)
	print("SaveManager: Deleted save slot ", slot)
	return true
