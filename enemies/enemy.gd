extends CharacterBody2D

class_name Enemy

signal damaged

@export var hp: float
@export var death_particles: PackedScene
@export var quest_data_to_set_on_death: String = ""
@export var quest_data: bool

@onready var player: Player = get_tree().current_scene.player
@onready var tilemap_floor: TileMapLayer = get_tree().current_scene.tilemap_floor
@onready var camera: Camera = get_tree().current_scene.camera

var invincible: bool = false
var spawner: EntitySpawner = null

func _ready() -> void:
	add_to_group("persist", true)
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

func damage(amount: float) -> void:
	if not invincible:
		damaged.emit()
		hp -= amount
		if hp <= 0:
			camera.camera_bump(Vector2(2, 2), 0.05, Vector2(0.5, 0.5))
			await get_tree().create_timer(0.3).timeout
			queue_free()

func _notification(object):
	if object == NOTIFICATION_PREDELETE:
		if death_particles and hp <= 0:
			if quest_data_to_set_on_death and quest_data:
				GlobalData.quest_data[quest_data_to_set_on_death] = quest_data
			var particles: Node2D = death_particles.instantiate()
			particles.position = position
			add_sibling(particles)

func on_save(data_list: Dictionary) -> void:
	if not spawner:
		var save_data: Dictionary = {
			
		}
		data_list[name] = save_data
	
func on_load(data: Dictionary) -> void:
	if spawner:
		queue_free()
