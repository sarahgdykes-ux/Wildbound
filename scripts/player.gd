extends CharacterBody2D

## Player character controller
## Handles movement and basic player actions

const SPEED = 200.0
const INTERACTION_DISTANCE = 60.0

var save_menu: Control = null
var inventory_ui: Control = null

func _ready():
	# Load save menu
	var save_menu_scene = load("res://scenes/save_menu.tscn")
	save_menu = save_menu_scene.instantiate()
	get_tree().root.add_child(save_menu)
	save_menu.visible = false
	
	# Load inventory UI
	var inventory_scene = load("res://scenes/inventory_ui.tscn")
	inventory_ui = inventory_scene.instantiate()
	get_tree().root.add_child(inventory_ui)
	inventory_ui.visible = false

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if _is_dialogue_active() or _is_encounter_active() or _is_battle_active():
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Get the input direction
	var direction := Vector2.ZERO

	# Horizontal movement
	if Input.is_action_pressed("move_left"):
		direction.x -= 1.0
	if Input.is_action_pressed("move_right"):
		direction.x += 1.0

	# Vertical movement
	if Input.is_action_pressed("move_up"):
		direction.y -= 1.0
	if Input.is_action_pressed("move_down"):
		direction.y += 1.0

	# Normalize diagonal movement
	if direction != Vector2.ZERO:
		direction = direction.normalized()

	# Set velocity
	velocity = direction * SPEED

	# Move the character
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	# Handle menu/escape key for save menu
	if event.is_action_pressed("menu"):
		if save_menu and not save_menu.visible:
			save_menu.show_menu()
		elif save_menu and save_menu.visible:
			save_menu.hide_menu()
		return
	
	# Handle inventory key (I key)
	if event.is_action_pressed("inventory"):
		if inventory_ui:
			if inventory_ui.visible:
				inventory_ui.hide_inventory()
			else:
				inventory_ui.show_inventory()
		return
	
	if not event.is_action_pressed("interact") or event.is_echo():
		return
	if not _is_dialogue_active() and not _is_encounter_active() and not _is_battle_active() and not (save_menu and save_menu.visible) and not (inventory_ui and inventory_ui.visible):
		_try_interact()

func _is_dialogue_active() -> bool:
	var dialogue_box = get_tree().get_first_node_in_group("dialogue_box")
	return dialogue_box != null and dialogue_box.visible

func _is_encounter_active() -> bool:
	var encounter_ui: CanvasItem = get_tree().get_first_node_in_group("encounter_ui") as CanvasItem
	return encounter_ui != null and encounter_ui.visible

func _is_battle_active() -> bool:
	var battle: CanvasItem = get_tree().get_first_node_in_group("battle_overlay") as CanvasItem
	return battle != null and battle.visible

func _try_interact():
	# Use simple distance check for all interactables
	for node in get_tree().get_nodes_in_group("interactable"):
		if node.has_method("interact"):
			var distance = global_position.distance_to(node.global_position)
			if distance < INTERACTION_DISTANCE:
				node.interact()
				print("Player: Interacted with ", node.name)
				return
