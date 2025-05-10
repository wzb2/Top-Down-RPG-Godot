extends Node2D

class_name WanderComponent

@export var wander_radius: float = 75
@export var min_delay: float = 2
@export var max_delay: float = 5
@export var speed: float = 10
@export var player_detection_radius: float = 25

@onready var timer: Timer = $Timer
@onready var player: Player = get_tree().current_scene.player

@onready var parent: CharacterBody2D = get_parent()
var home: Vector2

var setpoint: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.DOWN

func set_new_setpoint() -> void:
	timer.start(min_delay + (max_delay - min_delay) * randf())
	setpoint = Vector2.from_angle(randf() * 2 * PI) * randf() * wander_radius + home

func _ready() -> void:
	home = parent.global_position
	set_new_setpoint()
	
func _physics_process(_delta: float) -> void:
	if timer.is_stopped():
		var vector_to_setpoint = setpoint - parent.global_position
		if vector_to_setpoint.length() < 1:
			set_new_setpoint()
		else:
			direction = vector_to_setpoint.normalized()
			parent.velocity = direction * speed
			var collision: KinematicCollision2D = parent.get_last_slide_collision()
			if collision:
				set_new_setpoint()
			var vector_to_player: Vector2 = player.global_position - parent.global_position
			if vector_to_player.length() < player_detection_radius:
				parent.velocity = Vector2.ZERO
				direction = vector_to_player.normalized()
			parent.move_and_slide()
