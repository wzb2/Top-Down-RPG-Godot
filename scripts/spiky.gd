extends CharacterBody2D

class_name Spiky

const FRICTION: float = 0.8

const SPEED: float = 7

var player: Player
@onready var raycast: RayCast2D = $RayCast2D

var movement_vector: Vector2 = Vector2.ZERO
var can_see_player: bool = false



func movement() -> void:
	raycast.target_position = player.position
	
	if raycast.is_colliding():
		velocity = Globals.velocity_update(velocity, Vector2.ZERO, FRICTION) * SPEED
	else:
		velocity = Globals.velocity_update(velocity, movement_vector, FRICTION) * SPEED
	
	move_and_slide()
