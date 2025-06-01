extends InventoryItem

class_name EquipmentItem

@export var type: Types

const DEFAULT_EFFECTS: Dictionary = {
	"speed_multiplier": 1.0,
	"damage_out_multiplier": 1.0,
	"damage_out_modifier": 0.0,
	"damage_in_multiplier": 1.0,
	"stamina_usage_multiplier": 1.0,
	"stamina_regen_multiplier": 1.0
}

@export var effects_dict: Dictionary = {
	"speed_multiplier": 1.0,
	"damage_out_multiplier": 1.0,
	"damage_out_modifier": 0.0,
	"damage_in_multiplier": 1.0,
	"stamina_usage_multiplier": 1.0,
	"stamina_regen_multiplier": 1.0
}

enum Types {
	ACCESSORY,
	GEM
}
