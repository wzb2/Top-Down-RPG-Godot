extends CharacterBody2D

class_name Player


@export var speed = 8

var movement_vector

# Called when the node enters the scene tree for the first time.
func _ready():
	velocity = Vector2.ZERO
	position.x = 80
	position.y = 50
	


func _physics_process(_delta):
	velocity *= 0.8

	movement_vector = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)
	
	var modified_movement_vector = Vector2.ZERO
	if movement_vector.length() > 0:
		modified_movement_vector = movement_vector.normalized() + movement_vector.x * Vector2(0, sin(deg_to_rad(get_tile_incline())))
		modified_movement_vector = modified_movement_vector.normalized() * speed * get_tile_speed_modifier()
	velocity += modified_movement_vector

	move_and_slide()
	

func get_custom_floor_tile_data(pos: Vector2, key: String):
	var current_cell = $"../TileMap/Floor".local_to_map($"../TileMap/Floor".to_local(pos))
	var data = $"../TileMap/Floor".get_cell_tile_data(current_cell)
	if data:
		return data.get_custom_data(key)
	else:
		return null

func get_tile_incline():
	var data = get_custom_floor_tile_data(position, "Incline")
	if data != null:
		return data
	else:
		return 0
		
func get_tile_speed_modifier():
	var data = get_custom_floor_tile_data(position, "Speed Reduction")
	if data != null:
		return Vector2(1, 1) - data
	else:
		return Vector2(1, 1)
