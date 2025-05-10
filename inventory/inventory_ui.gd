extends CanvasLayer

class_name Inventory_UI

@onready var player: Player = get_parent()
@onready var slots: Array[Node] = $Control/ColorRect/GridContainer.get_children()
@onready var player_inventory: Inventory = preload("res://inventory/player_inventory.tres")

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("inventory"):
		if visible:
			close()
		else:
			open()

func _ready() -> void:
	player_inventory.update.connect(update_slots)
	update_slots()
	close()


func update_slots() -> void:
	for i in range(min(player_inventory.slots.size(), slots.size())):
		slots[i].update(player_inventory.slots[i])

func open() -> void:
	if not player.is_talking:
		show()
		player.set_process_input(false)
	
func close() -> void:
	hide()
	player.set_process_input(true)
