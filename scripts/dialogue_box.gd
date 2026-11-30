extends Control

## Dialogue Box UI
## Displays dialogue with typing effect and continues on input

signal dialogue_started
signal dialogue_finished

@onready var speaker_label: Label = $Panel/SpeakerLabel
@onready var dialogue_label: RichTextLabel = $Panel/DialogueLabel
@onready var continue_label: Label = $Panel/ContinueLabel

var dialogue_lines: Array = []
var current_line: int = 0
var is_typing: bool = false
var typing_speed: float = 0.02
var can_continue: bool = false

func _ready() -> void:
	visible = false
	continue_label.visible = false

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_echo():
		return

	if event.is_action_pressed("interact") or event.is_action_pressed("move_down"):
		get_viewport().set_input_as_handled()
		if is_typing:
			_finish_typing()
		elif can_continue:
			advance_dialogue()

## Start a new dialogue
func start_dialogue(speaker: String, lines: Array) -> void:
	dialogue_lines = lines
	current_line = 0
	speaker_label.text = speaker
	visible = true
	can_continue = false
	continue_label.visible = false
	add_to_group("dialogue_box")
	emit_signal("dialogue_started")
	_type_line(dialogue_lines[current_line])

## Type out the current line with animation
func _type_line(text: String) -> void:
	var line_index := current_line
	is_typing = true
	dialogue_label.text = ""
	continue_label.text = "Press Space to finish"
	continue_label.visible = true
	for i in range(text.length()):
		dialogue_label.text += text[i]
		await get_tree().create_timer(typing_speed).timeout
		if current_line != line_index or not is_typing:
			return
	_finish_typing()

## Finish typing animation immediately
func _finish_typing() -> void:
	is_typing = false
	dialogue_label.text = dialogue_lines[current_line]
	can_continue = true
	continue_label.text = "Press Space to continue"
	continue_label.visible = true

## Advance to the next dialogue line
func advance_dialogue() -> void:
	current_line += 1
	if current_line < dialogue_lines.size():
		can_continue = false
		continue_label.visible = false
		_type_line(dialogue_lines[current_line])
	else:
		# Dialogue finished
		visible = false
		emit_signal("dialogue_finished")
