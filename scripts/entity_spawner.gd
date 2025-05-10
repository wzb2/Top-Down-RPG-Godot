extends Node2D

class_name EntitySpawner

@onready var player: Player = get_tree().current_scene.player

@export var entity_scene: PackedScene
@export var spawn_area_radius: float = 0

@onready var raycast: RayCast2D = RayCast2D.new()

var entities: Array[Node2D] = []

var tilemap_floor: TileMapLayer

var pre_spawn_func: Callable

func _ready() -> void:
	tilemap_floor = get_tree().current_scene.tilemap_floor
	add_child(raycast)

func spawn_entity(pos_offset: Vector2 = Vector2.ZERO) -> void:
	var relative_enemy_pos: Vector2 = (pos_offset + Vector2(randf(), randf()) * spawn_area_radius).round()
	
	raycast.target_position = relative_enemy_pos
	raycast.force_raycast_update()
	
	if not raycast.is_colliding():
		var entity = entity_scene.instantiate()
		entity.spawner = self
		entity.position = relative_enemy_pos + global_position
		entities.append(entity)
		if pre_spawn_func:
			pre_spawn_func.call()
		tilemap_floor.add_sibling.call_deferred(entity)
		

func clear_invalid_entities_from_list() -> void:
	if not entities.is_empty():
		for e in range(len(entities) - 1, -1, -1): # Iterate backwards to prevent unwanted shifting of elements yet to be iterated through
			if not is_instance_valid(entities[e]):
				entities.remove_at(e)
