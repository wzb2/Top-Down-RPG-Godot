extends Node2D

@onready var splat: CPUParticles2D = $Splat
@onready var poof: CPUParticles2D = $Poof

func _ready() -> void:
	get_tree().current_scene.camera.camera_bump(Vector2(4, 4), 0.05, Vector2(0.5, 0.5))
	splat.emitting = true
	poof.emitting = true


func _on_splat_finished() -> void:
	queue_free()
