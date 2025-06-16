extends Node2D

class_name TimeAndDistanceItemSpawner

@export var item: InventoryItem
@export_range(1, 99) var amount: int = 1

@export var spawn_area_radius: float = 0
@export var min_spawn_distance: float = 200
@export var min_spawn_time: float = 20
@export var spawn_entity_on_start: bool = true
@export_range(1, 99) var max_number_of_entities: int = 1

@onready var spawner: TimeAndDistanceEntitySpawner = preload("res://scenes/time_and_distance_entity_spawner.tscn").instantiate()

func _ready() -> void:
	spawner.remove_from_group("persist")
	spawner.entity_scene = preload("res://scenes/item_pickup.tscn")
	spawner.pre_spawn_func = Callable(self, "modify_latest_item")
	spawner.spawn_area_radius = spawn_area_radius
	spawner.min_spawn_distance = min_spawn_distance
	spawner.min_spawn_time = min_spawn_time
	spawner.spawn_entity_on_start = spawn_entity_on_start
	spawner.max_number_of_entities = max_number_of_entities
	add_child(spawner)

func modify_latest_item() -> void:
	spawner.entities[-1].item = item
	spawner.entities[-1].amount = amount

func on_save(data_list: Dictionary) -> void:
	spawner.on_save(data_list)
	
func on_load(data: Dictionary) -> void:
	spawner.on_load(data)
