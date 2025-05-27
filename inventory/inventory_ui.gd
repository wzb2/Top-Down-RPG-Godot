extends PauseMenu

class_name InventoryUI

@onready var displayBox: VBoxContainer = $Control/ColorRect/VBoxContainer
@onready var displaySprite: Sprite2D = $Control/ColorRect/VBoxContainer/displaySprite
@onready var displayNameLabel: Label = $Control/ColorRect/VBoxContainer/NameLabel
@onready var displayTypeLabel: Label = $Control/ColorRect/VBoxContainer/TypeLabel
@onready var displayDescriptionLabel: RichTextLabel = $Control/ColorRect/VBoxContainer/RichTextLabel

@onready var normal_slots: Array[Node] = $Control/ColorRect/GridContainer.get_children()
@onready var equipment_slots: Array[Node] = $Control/ColorRect/EquipmentGridContainer.get_children()
@onready var equipped_accessories_slots: Array[Node] = $Control/ColorRect/CurrentEquippedGridContainer.get_children()

@onready var player_inventory: Inventory = preload("res://inventory/player_inventory.tres")
@onready var player_equipment_inventory: Inventory = preload("res://inventory/player_equipment_inventory.tres")
@onready var player_equipped_accessories_inventory: Inventory = preload("res://inventory/player_equiped_accessories_inventory.tres")

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("esc"):
		if visible:
			close()
			
	elif Input.is_action_just_pressed("inventory"):
		if visible:
			close()
		else:
			open()

func _ready() -> void:
	player_inventory.update.connect(update_normal_slots)
	player_equipment_inventory.update.connect(update_equipment_slots)
	player_equipped_accessories_inventory.update.connect(update_equipped_accessories_slots)
	update_normal_slots()
	update_equipment_slots()
	update_equipped_accessories_slots()


func update_normal_slots() -> void:
	update_slots(player_inventory, normal_slots)

func update_equipment_slots() -> void:
	update_slots(player_equipment_inventory, equipment_slots)

func update_equipped_accessories_slots() -> void:
	update_slots(player_equipped_accessories_inventory, equipped_accessories_slots)
	player.speed_multiplier = 1
	player.damage_out_multiplier = 1
	player.damage_out_modifier = 0
	player.damage_in_multiplier = 1
	for slot in equipped_accessories_slots:
		var item: EquipmentItem = slot.current_item
		if item:
			player.speed_multiplier *= item.speed_multiplier
			player.damage_out_multiplier *= item.damage_out_multiplier
			player.damage_out_modifier += item.damage_out_modifier
			player.damage_in_multiplier *= item.damage_in_multiplier

func update_slots(inventory: Inventory, slots: Array[Node]) -> void:
	for i in range(min(inventory.slots.size(), slots.size())):
		slots[i].update(inventory.slots[i])
