extends CharacterBody2D

class_name Spiky

const FRICTION: float = 0.8

const NORMAL_SPEED: float = 6
const SEARCH_SPEED: float = 3

const AGRO_DISTANCE: float = 150

const STOP_PURSUIT_DISTANCE: float = 300
const MIN_PURSUIT_DISTANCE: float = 8
const START_SEARCH_DISTANCE: float = 2

const SEARCH_EXIT_THRESHOLD: float = 0.9996
const SEARCH_ANGLE_CHANGE_THRESHOLD: float = 0.996
const SEARCH_RANGE: float = deg_to_rad(90)
const MAX_SEARCH_DISTANCE: float = 150
const MAX_MOVEMENT_PAUSE_TIME: float = 1.25
const MIN_MOVEMENT_PAUSE_TIME: float = 0.1

const STOP_ATTACK_START_PURSUIT_DISTANCE: float = 25

const LUNGE_SPEED_MULTIPLIER: float = 1
const BACK_SPEED_MULTIPLIER: float = 0.2

const DAMAGE: float = 5

var player: Player
var tilemap_stairs: TileMapLayer

@onready var raycast: RayCast2D = $RayCast2D
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var pause_movement_timer: Timer = $PauseMovementTimer
@onready var attack_cooldown_timer: Timer = $AttackCooldownTimer
@onready var search_timer: Timer = $SearchTimer

var last_seen_player_pos: Vector2
var last_seen_player_vel: Vector2

var vector_to_player: Vector2
var vector_to_last_seen_player_pos: Vector2



var movement_vector: Vector2 = Vector2.ZERO

var can_see_player: bool = false

var search_angle_modifier: float = 0



var direction: Vector2 = Vector2.ZERO

var collide: bool = false
var was_colliding: bool = false

var speed: float = NORMAL_SPEED

enum States {IDLE, PURSUING, SEARCHING, ATTACKING}
var current_state: States = States.IDLE


func _ready() -> void:
	player = get_tree().current_scene.player
	tilemap_stairs = get_tree().current_scene.tilemap_floor
	
	last_seen_player_pos = player.position
	last_seen_player_vel = player.velocity

	vector_to_player = player.position - position
	vector_to_last_seen_player_pos = last_seen_player_pos - position


func _physics_process(_delta: float) -> void:
	movement()
	animation()



func movement() -> void:	
	vector_to_player = player.position - position
	vector_to_last_seen_player_pos = last_seen_player_pos - position
	
	raycast.target_position = player.position - position
	can_see_player = not raycast.is_colliding()
	var touching_player: bool = vector_to_player.length() < MIN_PURSUIT_DISTANCE
	
	match (current_state):
		States.IDLE:
			movement_vector = Vector2.ZERO
			if can_see_player and vector_to_player.length() < AGRO_DISTANCE:
				current_state = States.PURSUING
				
		States.PURSUING:
			speed = NORMAL_SPEED
			if can_see_player:
				movement_vector = vector_to_player
				last_seen_player_vel = player.velocity
				last_seen_player_pos = player.position - last_seen_player_vel.normalized() * 10
			else:
				movement_vector = vector_to_last_seen_player_pos
			if movement_vector.length() > STOP_PURSUIT_DISTANCE:
				current_state = States.IDLE
			elif movement_vector.length() < START_SEARCH_DISTANCE and not can_see_player:
				current_state = States.SEARCHING
				search_angle_modifier = 0
				search_timer.start()
			if touching_player:
				if can_see_player:
					current_state = States.ATTACKING
			movement_vector = movement_vector.normalized()
		
		States.SEARCHING:
			speed = SEARCH_SPEED
			
			if pause_movement_timer.is_stopped():
				movement_vector = last_seen_player_vel.normalized().rotated(search_angle_modifier)
				if randf() > SEARCH_ANGLE_CHANGE_THRESHOLD:
					search_angle_modifier = randf() * SEARCH_RANGE
					pause_movement_timer.start(randf() * (MAX_MOVEMENT_PAUSE_TIME - MIN_MOVEMENT_PAUSE_TIME) + MIN_MOVEMENT_PAUSE_TIME)
				if collide and not was_colliding:
					var bounce_vector: Vector2 = get_last_slide_collision().get_normal()
					last_seen_player_vel = velocity.bounce(bounce_vector)
					search_angle_modifier = randf() * SEARCH_RANGE
			else:
				movement_vector = Vector2.ZERO
			if randf() > SEARCH_EXIT_THRESHOLD or vector_to_last_seen_player_pos.length() > MAX_SEARCH_DISTANCE or search_timer.is_stopped():
				current_state = States.IDLE
			if can_see_player:
				current_state = States.PURSUING
		
		States.ATTACKING:
			if attack_cooldown_timer.is_stopped():
				movement_vector = vector_to_player.normalized() * LUNGE_SPEED_MULTIPLIER
				if touching_player:
					attack_cooldown_timer.start()
					player.damage(DAMAGE)
			else:
				movement_vector = -vector_to_player.normalized() * BACK_SPEED_MULTIPLIER
			if vector_to_player.length() > STOP_ATTACK_START_PURSUIT_DISTANCE or not can_see_player:
				current_state = States.PURSUING
	
	
	velocity = Globals.velocity_update(velocity * Globals.get_tile_speed_modifier(position, tilemap_stairs), movement_vector * speed, FRICTION)
	was_colliding = collide
	collide = move_and_slide()


func animation():
	if movement_vector:# and not current_state == States.ATTACKING:
		if current_state == States.ATTACKING:
			direction = vector_to_player.normalized()
		else:
			direction = velocity.normalized()
	animation_tree.set("parameters/blend_position", direction)
