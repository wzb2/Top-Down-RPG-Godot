extends MenuButton

class_name InventorySlotUI

@onready var sprite: Sprite2D = $Sprite2D
@onready var amount_label: Label = $Sprite2D/Label
@onready var ui: InventoryUI = get_parent().get_parent().get_parent().get_parent()

var current_item: InventoryItem

func _ready() -> void:
	get_popup().window_input.connect(popup_input)
	get_popup().index_pressed.connect(menu_item_clicked)

func update(slot: InventorySlot) -> void:
	get_popup().clear()
	if slot.item:
		current_item = slot.item
		sprite.frame = slot.item.texture_index
		if slot.amount > 1:
			amount_label.text = str(slot.amount)
			amount_label.show()
		else:
			amount_label.hide()
		sprite.show()
		get_popup().add_item(slot.item.name)
		get_popup().set_item_disabled(0, true)
		get_popup().set_item_as_separator(0, true)
		
		for i in range(len(current_item.actions)):
			var updated_action: InventoryAction = current_item.actions[i]
			if updated_action.name == "Equip":
				if slot is EquippedInventorySlot:
					updated_action = preload("res://inventory/unequipAction.tres")
					current_item.actions[i] = updated_action
			elif updated_action.name == "Unequip":
				if not slot is EquippedInventorySlot:
					updated_action = preload("res://inventory/equipAction.tres")
					current_item.actions[i] = updated_action
			get_popup().add_item(updated_action.name)
	else:
		sprite.hide()
		current_item = null
	get_popup().add_theme_font_size_override("font_size", 5)
	get_popup().set("theme_override_font_sizes/font_separator_size", 6)

func popup_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		get_popup().hide()

func menu_item_clicked(index: int) -> void:
	var action: InventoryAction = current_item.actions[index - 1]
	var args: Array = action.additional_args.duplicate()
	args.push_front(current_item)
	args.push_front(get_tree())
	ActionsList.new().callv(action.function_name, args)

func _on_about_to_popup() -> void:
	if get_popup().item_count <= 0:
		get_popup().call_deferred("hide")


func _on_mouse_entered() -> void:
	if current_item:
		ui.displaySprite.frame = current_item.texture_index
		ui.displayNameLabel.text = current_item.name
		ui.displayDescriptionLabel.text = current_item.description
		if current_item is EquipmentItem:
			ui.displayTypeLabel.text = str(EquipmentItem.Types.keys()[current_item.type])
		else:
			ui.displayTypeLabel.text = "ITEM"
		ui.displayBox.show()
	else:
		ui.displayBox.hide()


func _on_mouse_exited() -> void:
	ui.displayBox.hide()
