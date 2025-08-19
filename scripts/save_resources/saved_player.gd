extends Resource

class_name SavedPlayer

@export var player_position: Vector2
@export var player_hp: float
@export var player_inventory_slots: Array[InventorySlot]
@export var player_equipment_inventory_slots: Array[InventorySlot]
@export var player_equipped_accessories_inventory_slots: Array[InventorySlot]

@export var quest_data: Dictionary = {}
@export var map_marker_data: Array[Dictionary] = []

@export var current_level_name: String
