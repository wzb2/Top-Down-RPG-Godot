extends CharacterBody2D

class_name Player


const SPEED: float = 8

@onready var animation_tree = $PlayerAnimationTree
@onready var slice_animation_player = $SliceAnimationPlayer
@onready var slice_sprite = $Slice

var movement_vector: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready():
	velocity = Vector2.ZERO


func _physics_process(_delta: float) -> void:
	movement()
	animation()
	





func movement():
	velocity *= 0.8
	
	movement_vector = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	).normalized()
	
	var modified_movement_vector: Vector2 = Vector2.ZERO
	if movement_vector.length() > 0:
		modified_movement_vector = movement_vector + movement_vector.x * Vector2(0, sin(deg_to_rad(get_tile_incline_angle())))
		modified_movement_vector = modified_movement_vector.normalized() * SPEED * get_tile_SPEED_modifier()
	velocity += modified_movement_vector
	
	move_and_slide()
	
func animation():
	if movement_vector:
		direction = movement_vector.normalized()
	
	animation_tree.set("parameters/WalkBlendSpace/blend_position", direction)
	animation_tree.set("parameters/IdleBlendSpace/blend_position", direction)
	
	if Input.is_action_just_pressed("attack"):
		var attack_angle = direction.angle() - deg_to_rad(90)
		slice_sprite.global_rotation = attack_angle
		if attack_angle >= deg_to_rad(-90) and attack_angle <= deg_to_rad(180):
			slice_sprite.z_index = 0
		else:
			slice_sprite.z_index = -1
		slice_animation_player.play("Slice")
		print(rad_to_deg(attack_angle))







func get_custom_floor_tile_data(pos: Vector2, key: String):
	var current_cell = $"../TileMap/Floor".local_to_map($"../TileMap/Floor".to_local(pos))
	var data = $"../TileMap/Floor".get_cell_tile_data(current_cell)
	if data:
		return data.get_custom_data(key)
	else:
		return null

func get_tile_incline_angle() -> float:
	var data = get_custom_floor_tile_data(position, "Incline Angle")
	if data != null:
		return data
	else:
		return 0
		
func get_tile_SPEED_modifier() -> Vector2:
	var data = get_custom_floor_tile_data(position, "Speed Reduction")
	if data != null:
		return Vector2(1, 1) - data
	else:
		return Vector2(1, 1)
