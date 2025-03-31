extends CharacterBody2D

class_name Player


@export var speed = 8

var movementVector
#test
# Called when the node enters the scene tree for the first time.
func _ready():
	velocity = Vector2.ZERO
	position.x = 80
	position.y = 50
	


func _physics_process(_delta):
	velocity *= 0.8

	movementVector = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)
	
	if movementVector.length() > 0:
		movementVector = movementVector.normalized() * speed
	velocity += movementVector

	move_and_slide()
