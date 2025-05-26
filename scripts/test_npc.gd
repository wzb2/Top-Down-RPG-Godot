extends Npc

@onready var player: Player = get_tree().current_scene.player

func _on_dialog_box_dialog_ended(tree: int, branch: int) -> void:
	if branch == 1 and tree == 0:
		player.pickup_item(preload("res://inventory/equipment_items/bracelet.tres"), 1)
