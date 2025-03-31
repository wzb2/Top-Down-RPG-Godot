extends CharacterBody2D

class_name Player

signal bonk

@export var speed = 8
@export var animation_speed = 0.04
@export var animation_threshold = 2
# max walk velocity is 60
@export var zoomy_threshold = 125
@export var dash_speed = 10
@export var max_energy = 800
var movementVector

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
