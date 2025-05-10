extends Panel

class_name InventorySlotUI

@onready var sprite: Sprite2D = $Sprite2D
@onready var amount_label: Label = $Sprite2D/Label

func update(slot: InventorySlot) -> void:
	if slot.item:
		sprite.frame = slot.item.texture_index
		if slot.amount > 1:
			amount_label.text = str(slot.amount)
			amount_label.show()
		else:
			amount_label.hide()
		sprite.show()
	else:
		sprite.hide()
