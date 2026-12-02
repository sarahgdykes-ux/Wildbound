extends Node2D

## Whispering Woods scene
## Introduction to exploration and taming

@onready var taming_ui = $HUDLayer/TamingUI
@onready var party_count_label = $HUDLayer/PartyCount

var current_creature_data: Dictionary = {}
var current_creature_sprite: Node2D = null

func _ready():
	print("WhisperingWoods: Forest loaded")

	# Connect to village exit
	$VillageExit.body_entered.connect(_on_village_exit_entered)

	# Connect to ruins exit
	$RuinsExit.body_entered.connect(_on_ruins_exit_entered)

	# Connect to breakable wall
	$Obstacles/BreakableWall.wall_broken.connect(_on_wall_broken)

	# Connect creature encounters
	for creature in $Creatures.get_children():
		creature.taming_started.connect(_on_taming_started)
		# Set species IDs based on creature names
		if "Mosskit" in creature.name:
			creature.species_id = "mosskit"
		elif "Shroomble" in creature.name:
			creature.species_id = "shroomble"
		elif "Wispin" in creature.name:
			creature.species_id = "wispin"
		elif "Duskit" in creature.name:
			creature.species_id = "duskit"

	# Connect taming UI signals
	taming_ui.taming_success.connect(_on_taming_success)
	taming_ui.taming_failed.connect(_on_taming_failed)
	taming_ui.fled.connect(_on_fled)

	PartyManager.party_changed.connect(_update_party_count)
	_update_party_count()
	
	# Set up items
	for item in $Items.get_children():
		item.item_collected.connect(_on_item_collected)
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

func _on_taming_started(creature_data: Dictionary, creature_sprite: Node2D):
	print("WhisperingWoods: Taming started for ", creature_data.name)
	current_creature_data = creature_data
	current_creature_sprite = creature_sprite
	taming_ui.start_taming(creature_data, creature_sprite)

func _on_taming_success(species_id: String) -> void:
	var species_data := DataManager.get_creature(species_id)
	if species_data.is_empty():
		_on_taming_failed(species_id)
		return

	var new_creature := CreatureInstance.new()
	new_creature.initialize(species_data)
	new_creature.known_abilities = species_data.get("abilities", []).duplicate()
	new_creature.creature_id = species_id + "_" + str(randi_range(1000, 9999))
	if not PartyManager.add_creature(new_creature):
		SanctuaryManager.add_creature(new_creature)

	if current_creature_sprite:
		current_creature_sprite.queue_free()
	print("WhisperingWoods: Tamed ", species_id)
	current_creature_data = {}
	current_creature_sprite = null

func _on_taming_failed(_species_id: String) -> void:
	print("WhisperingWoods: Taming failed")
	if current_creature_sprite:
		current_creature_sprite.is_encountered = false
	current_creature_data = {}
	current_creature_sprite = null

func _on_fled() -> void:
	print("WhisperingWoods: Fled from creature")
	current_creature_data = {}
	current_creature_sprite = null

func _on_item_collected(_item_id: String):
	print("WhisperingWoods: Collected item: ", _item_id)
