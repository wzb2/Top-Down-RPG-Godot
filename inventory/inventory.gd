extends Resource

class_name Inventory

signal update()

@export var slots: Array[InventorySlot]

func insert(item: InventoryItem, amount: int) -> void:
	var item_slots: Array[InventorySlot] = slots.filter(func(slot): return slot.item == item) # slots that already have the item
	if item_slots.is_empty() or item is EquipmentItem:
		var empty_slots: Array[InventorySlot] = slots.filter(func(slot): return slot.item == null)
		empty_slots[0].item = item
		empty_slots[0].amount = amount
	else:
		item_slots[0].amount += amount
	update.emit()

func remove(item: InventoryItem, amount: int) -> void:
	var item_slots: Array[InventorySlot] = slots.filter(func(slot): return slot.item == item) # slots that already have the item
	if item_slots.is_empty():
		print("No items to remove")
	else:
		item_slots[0].amount -= amount
		if item_slots[0].amount <= 0:
			item_slots[0].item = null
			item_slots[0].amount = 0
	update.emit()
