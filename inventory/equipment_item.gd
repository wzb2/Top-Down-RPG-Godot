extends InventoryItem

class_name EquipmentItem

@export var type: Types

@export var speed_multiplier: float = 1
@export var damage_out_multiplier: float = 1
@export var damage_out_modifier: float = 0
@export var damage_in_multiplier: float = 1

enum Types {
	ACCESSORY,
	GEM
}
