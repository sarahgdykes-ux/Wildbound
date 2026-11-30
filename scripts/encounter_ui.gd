extends Control

## Encounter UI
## Displays when player encounters a wild creature

signal encounter_started(creature_data: Dictionary)
signal encounter_ended
signal taming_attempted
signal taming_success(creature_id: String)
signal taming_failed

@onready var creature_name = $Panel/CreatureName
@onready var taming_method = $Panel/TamingMethod
@onready var instruction = $Panel/Instruction
@onready var cancel_button = $Panel/CancelButton

var current_creature: Dictionary = {}
var is_active: bool = false
var taming_succeeded: bool = false
var guaranteed_tame: bool = false

func _ready():
	add_to_group("encounter_ui")
	visible = false
	cancel_button.pressed.connect(_on_cancel_pressed)

func start_encounter(creature_data: Dictionary, guarantee_first_attempt: bool = false) -> void:
	current_creature = creature_data
	taming_succeeded = false
	guaranteed_tame = guarantee_first_attempt
	creature_name.text = creature_data.name
	taming_method.text = "Taming Method: " + creature_data.taming_method.type.capitalize()
	instruction.text = "Press E to try taming."
	cancel_button.text = "Flee"
	is_active = true
	visible = true
	emit_signal("encounter_started", creature_data)

func _input(event: InputEvent) -> void:
	if not is_active:
		return

	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if event.is_echo():
			return
		if taming_succeeded:
			_on_continue_pressed()
		else:
			attempt_taming()

func attempt_taming() -> void:
	if not is_active or taming_succeeded:
		return
	emit_signal("taming_attempted")
	# Simple trust-based taming for now
	# In full implementation, this would check species-specific requirements
	var success: bool = guaranteed_tame or randi() % 2 == 0
	if success:
		emit_signal("taming_success", str(current_creature.get("species_id", "")))
		show_success()
	else:
		instruction.text = "Taming failed.\nPress E to try again or Flee."

func _on_cancel_pressed():
	if taming_succeeded:
		_on_continue_pressed()
		return
	end_encounter()
	emit_signal("taming_failed")

func end_encounter() -> void:
	is_active = false
	visible = false
	emit_signal("encounter_ended")

func show_success() -> void:
	taming_succeeded = true
	instruction.text = str(current_creature.get("name", "Creature")) + " was tamed!\nPress E or Continue to finish."
	cancel_button.text = "Continue"

func _on_continue_pressed():
	end_encounter()
