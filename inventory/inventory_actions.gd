extends Node

class_name ActionsList

# all actions need tree and item paramaters

static func heal(tree: SceneTree, item: InventoryItem, amount: float) -> void:
	var player: Player = tree.current_scene.player
	player.hp += amount
	player.inventory.remove(item, 1)
