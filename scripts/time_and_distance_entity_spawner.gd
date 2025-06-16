extends EntitySpawner

class_name TimeAndDistanceEntitySpawner

@export var min_spawn_distance: float = 200
@export var min_spawn_time: float = 20
@export var spawn_entity_on_start: bool = true
@export_range(1, 99) var max_number_of_entities: int = 1
@export var call_parent_ready_first: bool = false

@onready var timer: Timer = $Timer

var spawn_time_reached: bool = false
var far_enough: bool = false
var timer_timeout_counter: int = 0

func _ready() -> void:
	timer.wait_time = min_spawn_time
	if call_parent_ready_first:
		get_parent()._ready()
	if spawn_entity_on_start:
		super._ready()
		for i in range(max_number_of_entities):
			spawn_entity()

func _process(_delta: float) -> void:
	far_enough = abs(player.position - global_position).length() > min_spawn_distance
	
	if far_enough:
		clear_invalid_entities_from_list()
		if len(entities) < max_number_of_entities:
			if timer_timeout_counter > 0:
				spawn_entity()
				timer_timeout_counter -= 1
		else:
			timer_timeout_counter = 0
			
	if timer.is_stopped():
		if far_enough:
			timer.start(min_spawn_time)


func _on_timer_timeout() -> void:
	timer_timeout_counter += 1


func on_save(data_list: Dictionary) -> void:
	clear_invalid_entities_from_list()
	var save_data: Dictionary = {
		"timer_time": timer.time_left,
		"num_of_entities": len(entities)
	}
	if get_parent().name == "World":
		data_list[name] = save_data
	else:
		data_list[get_parent().name] = save_data
	
func on_load(data: Dictionary) -> void:
	clear_invalid_entities_from_list()
	for i in entities:
		i.queue_free()
	clear_invalid_entities_from_list()
	if data["timer_time"] > 0:
		timer.wait_time = data["timer_time"]
		timer.start()
	else:
		timer.stop()
	
	for i in range(data["num_of_entities"]):
		spawn_entity()
