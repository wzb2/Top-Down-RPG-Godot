extends Node2D

@export var player: Player
@export var camera: Camera
@export var tilemap_floor: TileMapLayer
@export var tilemap_trees: TileMapLayer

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
