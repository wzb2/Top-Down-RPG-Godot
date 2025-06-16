extends Node

class_name ActionsList

# all actions need tree and item paramaters

static func heal(tree: SceneTree, item: InventoryItem, amount: float) -> void:
	var player: Player = tree.current_scene.player
	player.hp += amount
	player.inventory.remove(item, 1)

static func equip(tree: SceneTree, item: InventoryItem) -> void:
	var player: Player = tree.current_scene.player
	if item is EquipmentItem:
		match item.type:
			EquipmentItem.Types.ACCESSORY:
				var empty_slots: Array[InventorySlot] = player.equipped_accessories_inventory.slots.filter(func(slot): return slot.item == null)
				if empty_slots.is_empty():
					print("Accessory slots full!")
				else:
					#item.actions = [preload("res://inventory/unequipAction.tres")]
					player.equipped_accessories_inventory.insert(item, 1)
					player.equipment_inventory.remove(item, 1)
			_:
				print("No inventory for that type!")

static func unequip(tree: SceneTree, item: InventoryItem) -> void:
	var player: Player = tree.current_scene.player
	match item.type:
		EquipmentItem.Types.ACCESSORY:
			var empty_slots: Array[InventorySlot] = player.equipment_inventory.slots.filter(func(slot): return slot.item == null)
			if not empty_slots.is_empty():
				#item.actions = [preload("res://inventory/equipAction.tres")]
				player.equipment_inventory.insert(item, 1)
				player.equipped_accessories_inventory.remove(item, 1)
		_:
			print("how?")
