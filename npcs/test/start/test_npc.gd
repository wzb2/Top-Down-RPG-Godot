extends Npc

@onready var player: Player = get_tree().current_scene.player

func _on_dialog_box_dialog_ended(tree: int, branch: int) -> void:
	GlobalData.quest_data["talked_to_bob"] = true
	if branch == 0 and tree == 3:
		player.pickup_item(preload("res://inventory/equipment_items/bracelet.tres"), 1)
		player.inventory.remove(preload("res://inventory/items/potion.tres"), 1)
		GlobalData.quest_data["got_bracelet"] = true

func _on_interact() -> void:
	for slot in player.inventory.slots:
		if slot.item:
			if slot.item.name == "Potion":
				GlobalData.quest_data["got_potion"] = true
	dialog_box.start_dialog()
