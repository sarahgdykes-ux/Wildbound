extends Node2D

## Whispering Woods scene
## Introduction to exploration and taming

@onready var encounter_ui = $HUDLayer/EncounterUI
@onready var party_count_label: Label = $HUDLayer/PartyCount

var current_creature_data: Dictionary = {}
var current_creature_sprite: Node2D = null
var first_tame_complete: bool = false

func _ready():
	print("WhisperingWoods: Forest loaded")

	# Connect to village exit
	$VillageExit.body_entered.connect(_on_village_exit_entered)
	
	# Connect to ruins exit
	$RuinsExit.body_entered.connect(_on_ruins_exit_entered)

	# Connect to breakable wall
	$Obstacles/BreakableWall.wall_broken.connect(_on_wall_broken)

	# Connect creature encounters
	first_tame_complete = PartyManager.get_party_size() > 0
	for creature in $Creatures.get_children():
		creature.encounter_started.connect(_on_creature_encounter)
	encounter_ui.taming_success.connect(_on_taming_success)
	encounter_ui.taming_failed.connect(_on_taming_failed)
	PartyManager.party_changed.connect(_update_party_count)
	_update_party_count()
	
	# Set up items
	for item in $Items.get_children():
		item.item_collected.connect(_on_item_collected)
		# Set item IDs based on node name
		if item.name == "Mushroom":
			item.item_id = "mushroom"
			item.item_name = "Mushroom"
		elif item.name == "Herb":
			item.item_id = "herb"
			item.item_name = "Herb"
		elif item.name == "Crystal":
			item.item_id = "crystal"
			item.item_name = "Crystal"

func _update_party_count() -> void:
	party_count_label.text = "Party: %d/%d" % [PartyManager.get_party_size(), PartyManager.MAX_PARTY_SIZE]

func _on_village_exit_entered(body: Node2D):
	if body.is_in_group("player"):
		print("WhisperingWoods: Player exiting to Bramblewick Village")
		get_tree().call_deferred("change_scene_to_file", "res://scenes/bramblewick_village.tscn")

func _on_ruins_exit_entered(body: Node2D):
	if body.is_in_group("player"):
		print("WhisperingWoods: Player exiting to Hollow Ruins")
		get_tree().call_deferred("change_scene_to_file", "res://scenes/hollow_ruins.tscn")

func _on_wall_broken():
	print("WhisperingWoods: Path opened!")

func _on_creature_encounter(creature_data: Dictionary, creature_sprite: Node2D):
	print("WhisperingWoods: Creature encountered: ", creature_data.name)
	if encounter_ui.is_active:
		return
	current_creature_data = creature_data
	current_creature_sprite = creature_sprite
	if first_tame_complete:
		_start_battle(creature_data)
	else:
		encounter_ui.start_encounter(creature_data, true)

func _start_battle(creature_data: Dictionary) -> void:
	var battle_scene = load("res://scenes/battle.tscn")
	var battle = battle_scene.instantiate()
	get_tree().root.add_child(battle)
	battle.battle_ended.connect(_on_battle_ended)

	var player_creature = PartyManager.get_party_member(0)
	if not player_creature:
		var mosskit_data = DataManager.get_creature("mosskit")
		player_creature = CreatureInstance.new()
		player_creature.initialize(mosskit_data)
		player_creature.creature_id = "mosskit_party_001"

	battle.start_battle(player_creature, creature_data)
	
func _on_taming_success(species_id: String) -> void:
	var species_data := DataManager.get_creature(species_id)
	if species_data.is_empty():
		_on_taming_failed()
		return
	
	var new_creature := CreatureInstance.new()
	new_creature.initialize(species_data)
	new_creature.known_abilities = species_data.get("abilities", []).duplicate()
	new_creature.creature_id = species_id + "_" + str(randi_range(1000, 9999))
	if not PartyManager.add_creature(new_creature):
		SanctuaryManager.add_creature(new_creature)
	first_tame_complete = true

	if current_creature_sprite:
		current_creature_sprite.queue_free()
	print("WhisperingWoods: Tamed ", species_id)
	current_creature_data = {}
	current_creature_sprite = null

func _on_battle_ended(result: String) -> void:
	print("WhisperingWoods: Battle ended: ", result)
	if result == "victory":
		var species_data := DataManager.get_creature(current_creature_data.species_id)
		var new_creature := CreatureInstance.new()
		new_creature.initialize(species_data)
		new_creature.creature_id = species_data.species_id + "_" + str(randi_range(1000, 9999))
		SanctuaryManager.add_creature(new_creature)
		if current_creature_sprite:
			current_creature_sprite.queue_free()
		current_creature_data = {}
		current_creature_sprite = null

func _on_taming_failed() -> void:
	if current_creature_sprite:
		current_creature_sprite.is_encountered = false
	current_creature_data = {}
	current_creature_sprite = null
