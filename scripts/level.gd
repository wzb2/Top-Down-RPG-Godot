extends Node2D

@export var player: Player
@export var camera: Camera
@export var tilemap_floor: TileMapLayer
@export var tilemap_trees: TileMapLayer
#@export var weather_map: Texture2D
#@export var weather_map_offset: Vector2i = Vector2i.ZERO

const MIN_TREE_TRANSPARENCY: float = 0.4
const TREE_TRANSPARENCY_UPDATE_RATE: float = 7
var current_tree_transpanency: float = 1
var tree_transpanency_setpoint: float = 1

func _process(_delta: float) -> void:
	if tilemap_trees.get_cell_source_id(tilemap_trees.local_to_map(tilemap_trees.to_local(player.position))) == -1:
		tree_transpanency_setpoint = 1
	else:
		tree_transpanency_setpoint = MIN_TREE_TRANSPARENCY
	
	current_tree_transpanency = Globals.update_proportional_controller_float(current_tree_transpanency, tree_transpanency_setpoint, TREE_TRANSPARENCY_UPDATE_RATE, _delta)
	tilemap_trees.modulate = Color(1, 1, 1, current_tree_transpanency)
	
	#if weather_map:
		#if player.position.x < weather_map.get_width() and player.position.y < weather_map.get_height() and player.position.x > weather_map_offset.x and player.position.y > weather_map_offset.y:
			#print(weather_map.get_image().get_pixel(player.position.x + weather_map_offset.x, player.position.y + weather_map_offset.y).b)
		#else:
			#print("out of bounds")
