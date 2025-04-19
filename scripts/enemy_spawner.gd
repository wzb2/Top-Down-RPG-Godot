extends Node2D

class_name EnemySpawner

@onready var player: Player = get_tree().current_scene.player

@export var enemy_scene: PackedScene
@export var spawn_area_radius: float = 0

@onready var raycast: RayCast2D = RayCast2D.new()

var enemies: Array[Enemy] = []

var tilemap_floor: TileMapLayer


func _ready() -> void:
	tilemap_floor = get_tree().current_scene.tilemap_floor
	add_child(raycast)

func spawn_enemy(pos_offset: Vector2 = Vector2.ZERO) -> void:
	var relative_enemy_pos: Vector2 = (pos_offset + Vector2(randf(), randf()) * spawn_area_radius).round()
	
	raycast.target_position = relative_enemy_pos
	raycast.force_raycast_update()
	
	if not raycast.is_colliding():
		var enemy: Enemy = enemy_scene.instantiate()
		enemy.spawner = self
		enemy.position = relative_enemy_pos + position
		enemies.append(enemy)
		add_sibling.call_deferred(enemy)
		

func clear_invalid_enemies_from_list() -> void:
	if not enemies.is_empty():
		for e in range(len(enemies) - 1, -1, -1): # Iterate backwards to prevent unwanted shifting of elements yet to be iterated through
			if not is_instance_valid(enemies[e]):
				enemies.remove_at(e)
