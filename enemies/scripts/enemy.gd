extends CharacterBody2D

class_name Enemy

signal damaged

@export var hp: float

@onready var player: Player = get_tree().current_scene.player
@onready var tilemap_floor: TileMapLayer = get_tree().current_scene.tilemap_floor
var invincible: bool = false
var spawner: EntitySpawner = null

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

func damage(amount: float) -> void:
	if not invincible:
		hp -= amount
		if hp <= 0:
			queue_free()
	damaged.emit()
