extends CanvasLayer

class_name PauseMenu

@onready var player: Player = get_tree().current_scene.player


func _ready() -> void:
	close()

func open() -> void:
	if not player.is_talking:
		show()
		get_tree().paused = true
		process_mode = PROCESS_MODE_ALWAYS
	
func close() -> void:
	hide()
	get_tree().paused = false
	process_mode = PROCESS_MODE_INHERIT
