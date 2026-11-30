extends Area2D

## Save Point
## Allows player to manually save the game

@onready var label: Label = $SaveLabel

func _ready():
	label.visible = false

func _process(_delta: float) -> void:
	# Check if player is nearby for label visibility
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var distance = global_position.distance_to(player.global_position)
		label.visible = distance < 60.0

func interact():
	print("SavePoint: Opening save menu...")
	var save_menu = get_tree().root.get_node_or_null("SaveMenu")
	if save_menu:
		save_menu.show_menu()
