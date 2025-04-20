extends EnemySpawner

class_name TimeAndDistanceSingleEnemySpawner

@export var min_spawn_distance: float = 200
@export var min_spawn_time: float = 20
@export var spawn_enemy_on_start: bool = true

@onready var timer: Timer = $Timer

var player_far_enough: bool = false
var spawn_time_reached: bool = false

func _ready() -> void:
	if spawn_enemy_on_start:
		super._ready()
		spawn_enemy()

func _process(_delta: float) -> void:
	if abs(player.position - position).length() > min_spawn_distance: # far enough
		if not player_far_enough: # just became far enough
			player_far_enough = true
		if spawn_time_reached:
			spawn_time_reached = false
			spawn_enemy()
			print("spawned enemy")
		
		clear_invalid_enemies_from_list()
		if timer.is_stopped() and enemies.is_empty():
				print("started timer")
				timer.start(min_spawn_time)
			
	else: # too close
		if player_far_enough: # just became too close
			player_far_enough = false
			


func _on_timer_timeout() -> void:
	spawn_time_reached = true
