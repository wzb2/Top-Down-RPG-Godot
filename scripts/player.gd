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
const MAX_STAMNA: float = 100

const BUMP_VELOCITY_THRESHOLD: float = 50
const BUMP_VELOCITY_MULTIPLIER: float = 0.5

@onready var animation_tree = $PlayerAnimationTree
@onready var slice_animation_player = $SliceAnimationPlayer
@onready var slice_sprite = $Slice

@export var tilemap_floor: TileMapLayer

var movement_vector: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.DOWN
var unmodified_velocity: Vector2 = Vector2.ZERO

var collide: bool = false

var sprinting: bool = false
var attacking: bool = false
var tired: bool = false
var stamina: float = MAX_STAMNA:
	set(value):
		if value > MAX_STAMNA * TIRED_RESET_PERCENTAGE_THRESHOLD and tired:
			tired = false
		if value > MAX_STAMNA:
			value = MAX_STAMNA
		elif value < 0:
			value = 0
			tired = true
		stamina = value

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	velocity = Vector2.ZERO

func _physics_process(_delta: float) -> void:
	update_inputs()
	movement(_delta)
	player_animation()
	




func update_inputs() -> void:
	sprinting = Input.is_action_pressed("sprint")
	attacking = Input.is_action_just_pressed("attack")
	
	movement_vector = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	).normalized()



func movement(_delta) -> void:
	# bouncce off wall
	if collide:
		var bounce_vector: Vector2 = get_last_slide_collision().get_normal()
		unmodified_velocity = unmodified_velocity.bounce(bounce_vector)
		if velocity.length() > BUMP_VELOCITY_THRESHOLD:
			unmodified_velocity *= BUMP_VELOCITY_MULTIPLIER
	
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
	
	unmodified_velocity = Globals.velocity_update(unmodified_velocity, movement_vector, FRICTION)
	velocity = Globals.velocity_update_with_stairs(unmodified_velocity, movement_vector, FRICTION, position, tilemap_floor, MAX_VELOCITY) * SPEED
	
	collide = move_and_slide()
	
 



func player_animation() -> void:
	if movement_vector:
		direction = movement_vector.normalized()
	
	animation_tree.set("parameters/TimeScale/scale", PLAYER_ANIMATION_SPEED * velocity.length() + 1)
	animation_tree.set("parameters/PlayerAnimationStates/WalkBlendSpace/blend_position", direction)
	animation_tree.set("parameters/PlayerAnimationStates/IdleBlendSpace/blend_position", direction)
	
