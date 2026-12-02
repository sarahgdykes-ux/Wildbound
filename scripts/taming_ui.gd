extends Control

## Taming UI
## Displays creature info and taming options

signal taming_success(creature_id: String)
signal taming_failed(creature_id: String)
signal fled

@onready var title = $Panel/Title
@onready var creature_name = $Panel/CreatureName
@onready var requirements = $Panel/Requirements
@onready var method = $Panel/Method
@onready var tame_button = $Panel/TameButton
@onready var flee_button = $Panel/FleeButton

var current_creature_data: Dictionary = {}
var current_creature_sprite: Node2D = null

func _ready():
	visible = false
	tame_button.pressed.connect(_on_tame)
	flee_button.pressed.connect(_on_flee)

func start_taming(creature_data: Dictionary, creature_sprite: Node2D):
	current_creature_data = creature_data
	current_creature_sprite = creature_sprite
	
	creature_name.text = creature_data.name.capitalize()
	
	# Display taming requirements
	var taming_req = creature_data.taming_method
	var req_text = ""
	
	match taming_req.type:
		"trust":
			var item = taming_req.requirements.get("item", "item")
			var approach = taming_req.requirements.get("approach", "normal")
			req_text = "Need: " + item.capitalize() + "\nApproach: " + approach.capitalize()
		"battle":
			req_text = "Win battle with low HP remaining"
		"quest":
			var description = taming_req.requirements.get("description", "Complete specific quest")
			req_text = description
		"discovery":
			var description = taming_req.requirements.get("description", "Discover its secret")
			req_text = description
		_:
			req_text = "Unknown method"
	
	requirements.text = req_text
	method.text = "Method: " + taming_req.type.capitalize()
	
	visible = true

func _on_tame():
	if not _check_requirements():
		_on_taming_failed()
		return
	
	# Perform taming attempt
	var taming_req = current_creature_data.taming_method
	var success = false
	
	match taming_req.type:
		"trust":
			success = _attempt_trust_taming()
		"battle":
			success = _attempt_battle_taming()
		"quest":
			success = _attempt_quest_taming()
		"discovery":
			success = _attempt_discovery_taming()
		_:
			success = false
	
	if success:
		emit_signal("taming_success", current_creature_data.species_id)
		visible = false
	else:
		_on_taming_failed()

func _check_requirements() -> bool:
	var taming_req = current_creature_data.taming_method
	
	match taming_req.type:
		"trust":
			var item = taming_req.requirements.get("item", "")
			if not InventoryManager.has_item(item):
				print("TamingUI: Missing required item: ", item)
				return false
		"battle":
			# TODO: Check battle result
			pass
		"quest":
			# For MVP, quest taming is auto-success (TODO: implement quest checking)
			pass
		"discovery":
			# For MVP, discovery taming is auto-success (TODO: implement discovery mechanics)
			pass
	
	return true

func _attempt_trust_taming() -> bool:
	var taming_req = current_creature_data.taming_method
	var item = taming_req.requirements.get("item", "")
	var approach = taming_req.requirements.get("approach", "normal")
	
	# Check approach (simplified for MVP)
	if approach == "patient":
		# Would require player to wait or be slow
		pass
	
	# Use the item
	if InventoryManager.has_item(item):
		InventoryManager.use_item(item)
		print("TamingUI: Used ", item, " for taming")
	
	# Calculate success chance (70% for trust taming)
	var success_chance = 0.7
	return randf() < success_chance

func _attempt_battle_taming() -> bool:
	# For MVP, this would trigger a battle with specific conditions
	# TODO: Implement battle taming
	print("TamingUI: Battle taming not yet implemented")
	return false

func _attempt_quest_taming() -> bool:
	# For MVP, this would check quest completion
	# TODO: Implement quest taming
	print("TamingUI: Quest taming - auto-success for MVP")
	return true

func _attempt_discovery_taming() -> bool:
	# For MVP, discovery taming is auto-success
	# TODO: Implement discovery mechanics (follow spores, find hidden locations)
	print("TamingUI: Discovery taming - auto-success for MVP")
	return true

func _on_taming_failed():
	print("TamingUI: Taming failed")
	emit_signal("taming_failed", current_creature_data.species_id)
	visible = false

func _on_flee():
	print("TamingUI: Fled from creature")
	emit_signal("fled")
	visible = false
