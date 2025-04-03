extends CharacterBody2D

class_name Player


const FRICTION: float = 0.8
const SPEED: float = 8
const DASH_SPEED_MULTIPLIER: float = 75
const SPRINT_SPEED_MULTIPLIER: float = 1.75
const MAX_VELOCITY: float = 500
const PLAYER_ANIMATION_SPEED: float = 0.01
const STAMINA_REGEN_REDUCTION_MULTIPLIER: float = 0.1
const TIRED_RESET_PERCENTAGE_THRESHOLD: float = 0.35
const STAMINA_REGEN_RATE: float = 20
const MAX_CAMERA_POSITION_OFFSET: float = 150

@onready var animation_tree = $PlayerAnimationTree
@onready var slice_animation_player = $SliceAnimationPlayer
@onready var slice_sprite = $Slice

@export var camera: Camera
@export var tilemap_floor: TileMapLayer

var movement_vector: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.DOWN
var unmodified_velocity: Vector2 = Vector2.ZERO

var zoom: bool = false
var sprinting: bool = false
var attacking: bool = false

@export var tired: bool = false
@export var max_stamina: float = 100
@export var stamina: float = max_stamina:
	set(value):
		if value > max_stamina * TIRED_RESET_PERCENTAGE_THRESHOLD and tired:
			tired = false
		if value > max_stamina:
			value = max_stamina
		elif value < 0:
			value = 0
			tired = true
		stamina = value

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	velocity = Vector2.ZERO
	
	camera.position = position
	camera.drag_horizontal_enabled = false
	camera.drag_vertical_enabled = false
	camera.reset_smoothing()
	camera.drag_horizontal_enabled = true
	camera.drag_vertical_enabled = true

func _physics_process(_delta: float) -> void:
	update_inputs()
	movement(_delta)
	player_animation()
	




func update_inputs() -> void:
	zoom = Input.is_action_pressed("zoom")
	sprinting = Input.is_action_pressed("sprint")
	attacking = Input.is_action_just_pressed("attack")
	
	movement_vector = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	).normalized()



func movement(_delta) -> void:
	unmodified_velocity *= FRICTION
	
	# stamina
	var stamina_increase: float = 1 - unmodified_velocity.length() * STAMINA_REGEN_REDUCTION_MULTIPLIER
	stamina += stamina_increase * (_delta * STAMINA_REGEN_RATE)
	
	# slice animation and dash
	if attacking:
		if movement_vector and !tired:
			stamina -= 5
			movement_vector *= DASH_SPEED_MULTIPLIER
		
		var attack_angle = direction.angle() - deg_to_rad(90)
		slice_sprite.global_rotation = attack_angle
		if attack_angle >= deg_to_rad(-90) and attack_angle <= deg_to_rad(180):
			slice_sprite.z_index = 0
		else:
			slice_sprite.z_index = -1
		slice_animation_player.play("Slice")
	
	# sprint
	if sprinting and !tired:
		stamina -= 0.2
		movement_vector *= SPRINT_SPEED_MULTIPLIER
	
	unmodified_velocity += movement_vector
	
	if unmodified_velocity.length() > 0:
		velocity = unmodified_velocity + unmodified_velocity.x * Vector2(0, sin(deg_to_rad(get_tile_incline_angle())))
		velocity = velocity.normalized() * SPEED * get_tile_speed_modifier() * unmodified_velocity.length()
	
	if velocity.length() > MAX_VELOCITY:
		velocity = velocity.normalized() * MAX_VELOCITY
	
	move_and_slide()
	
	# update camera position
	if zoom:
		camera.position.x = velocity.x * get_viewport_rect().size.x * 0.01
		camera.position.y = velocity.y * get_viewport_rect().size.y * 0.01
		if camera.position.length() > MAX_CAMERA_POSITION_OFFSET:
			camera.position = camera.position.normalized() * MAX_CAMERA_POSITION_OFFSET
		camera.position += position
		camera.zoom_setpoint = Vector2(0.6, 0.6)
		camera.position_smoothing_speed = 1.7
	else:
		camera.position = position
		camera.zoom_setpoint = Vector2(1, 1)
		camera.position_smoothing_speed = 5
		 



func player_animation() -> void:
	if movement_vector:
		direction = movement_vector.normalized()
	
	animation_tree.set("parameters/TimeScale/scale", PLAYER_ANIMATION_SPEED * velocity.length() + 1)
	animation_tree.set("parameters/PlayerAnimationStates/WalkBlendSpace/blend_position", direction)
	animation_tree.set("parameters/PlayerAnimationStates/IdleBlendSpace/blend_position", direction)
	








func get_custom_floor_tile_data(pos: Vector2, key: String):
	var current_cell = tilemap_floor.local_to_map(tilemap_floor.to_local(pos))
	var data = tilemap_floor.get_cell_tile_data(current_cell)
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
		
func get_tile_speed_modifier() -> Vector2:
	var data = get_custom_floor_tile_data(position, "Speed Reduction")
	if data != null:
		return Vector2(1, 1) - data
	else:
		return Vector2(1, 1)
